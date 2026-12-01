import Foundation
import NetworkingMiddle
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Records every request and answers it with the first handler that returns a reply.
final class NetworkServiceMock: NetworkService, @unchecked Sendable {
    struct Reply {
        var status = 200
        var json: Any = [String: Any]()
        /// Sent as is instead of `json` when set.
        var data: Data?
        var headers: [String: String] = [:]
    }

    private let lock = NSLock()
    private var handlers: [@Sendable (URLRequest) -> Reply?] = []
    private var recorded: [URLRequest] = []

    var requests: [URLRequest] {
        lock.withLock { recorded }
    }

    /// Answers the requests with this method whose path ends with `path` and whose query contains `query`.
    func on(
        _ method: String,
        _ path: String,
        query: [String: String] = [:],
        reply: @escaping @Sendable (URLRequest) -> Reply?
    ) {
        lock.withLock {
            handlers.append { request in
                guard request.httpMethod == method,
                      let url = request.url,
                      url.path.hasSuffix(path),
                      query.allSatisfy({ url.queryValue($0.key) == $0.value })
                else { return nil }

                return reply(request)
            }
        }
    }

    /// The requests with this method whose path ends with `path`.
    func requests(_ method: String, _ path: String) -> [URLRequest] {
        requests.filter { $0.httpMethod == method && $0.url?.path.hasSuffix(path) == true }
    }

    func dataTask(
        request: URLRequest,
        completionHandler: @escaping @Sendable (Data?, URLResponse?, Error?) -> Void
    ) -> NetworkTask {
        TaskMock { [self] in
            let handlers = lock.withLock {
                recorded.append(request)
                return self.handlers
            }
            guard let url = request.url, let reply = handlers.lazy.compactMap({ $0(request) }).first else {
                return completionHandler(nil, nil, URLError(.unsupportedURL))
            }

            let data = reply.data ?? (try? JSONSerialization.data(withJSONObject: reply.json))
            var headers = reply.headers
            headers["Content-Type"] = "application/json"
            let response = HTTPURLResponse(
                url: url,
                statusCode: reply.status,
                httpVersion: "HTTP/1.1",
                headerFields: headers
            )
            completionHandler(data, response, nil)
        }
    }

    func dataTask(
        url: URL,
        completionHandler: @escaping @Sendable (Data?, URLResponse?, Error?) -> Void
    ) -> NetworkTask {
        dataTask(request: URLRequest(url: url), completionHandler: completionHandler)
    }
}

private struct TaskMock: NetworkTask {
    let run: @Sendable () -> Void

    func resume() {
        run()
    }

    func cancel() {}
}

extension URL {
    func queryValue(_ name: String) -> String? {
        URLComponents(url: self, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == name }?.value
    }
}

extension URLRequest {
    /// The JSON body as a dictionary.
    var jsonBody: [String: Any]? {
        httpBody.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
    }
}
