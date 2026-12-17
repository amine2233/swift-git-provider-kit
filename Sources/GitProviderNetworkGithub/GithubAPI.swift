import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleOpenApiRuntime
import OpenAPIRuntime

/// Runs the calls of the repositories.
///
/// The OpenAPI transport drops the response headers, which hold the pagination, and the generated client
/// reports each error status its own way. The last response is therefore captured below the generated
/// client, so every HTTP error becomes the same ``GitProviderNetworkError``.
struct GithubAPI: Sendable {
    /// The number of items per page GitHub returns by default.
    static let defaultPageSize = 30
    /// The largest page GitHub returns.
    static let maximumPageSize = 100

    let baseURL: String
    let networkProvider: any NetworkProvider

    /// Runs one call of a generated client.
    ///
    /// - Parameter operation: Builds a client with the server URL and the transport, then calls it.
    /// - Returns: The output of the client and the `Link` header.
    func call<Output>(
        _ operation: (URL, any ClientTransport) async throws -> Output
    ) async throws -> (output: Output, link: GithubLink) {
        let capture = ResponseCapture()
        let provider = networkProvider.intercept { baseURL, request, next in
            let response = try await next(baseURL, request)
            capture.store(response)
            return response
        }
        let output: Output
        do {
            output = try await operation(
                URL(string: baseURL)!,
                NetworkProviderFactory.clientTransport(networkProvider: provider)
            )
        } catch {
            // The status explains the failure better than the decoding error of an unexpected body.
            if let response = capture.response {
                try Self.validate(response)
            }
            throw error
        }
        if let response = capture.response {
            try Self.validate(response)
        }
        return (output, GithubLink(header: capture.response.flatMap { Self.header("link", of: $0) }))
    }

    /// Sends a request the generated client cannot express: it omits `null`, which empties a field.
    func send(
        _ method: HTTPMethod,
        _ path: String,
        body: any RequestBody
    ) async throws -> any Response {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(path: path, method: method, body: body)
        )
        try Self.validate(response)
        return response
    }

    /// A decoder for the generated schemas outside of their client.
    static var jsonDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    private static func validate(_ response: any Response) throws {
        if let error = response.error {
            throw error
        }
        let status = response.statusCode
        guard !(200 ..< 300).contains(status) else { return }

        let json = response.body.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
        let message = json?["message"] as? String
        let details = (json?["errors"] as? [Any])?.compactMap(describe).joined(separator: ", ")
        let full = [message, details].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ": ")

        let isRateLimit = status == 403
            && (header("x-ratelimit-remaining", of: response) == "0"
                || header("retry-after", of: response) != nil
                || message?.localizedCaseInsensitiveContains("rate limit") == true)
        if isRateLimit {
            throw GitProviderNetworkError(code: .rateLimited, message: full)
        }
        throw GitProviderNetworkError.httpStatus(status, message: full.isEmpty ? nil : full)
    }

    private static func describe(_ error: Any) -> String? {
        guard let fields = error as? [String: Any] else { return error as? String }

        if let message = fields["message"] as? String {
            return message
        }
        let parts = [fields["field"], fields["code"]].compactMap { $0 as? String }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    /// Header names are case insensitive and their casing depends on the platform and the HTTP version.
    private static func header(_ name: String, of response: any Response) -> String? {
        let header = response.headers.first { ($0.key.base as? String)?.lowercased() == name }
        return header?.value.value as? String
    }
}

private final class ResponseCapture: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: (any Response)?

    var response: (any Response)? {
        lock.withLock { stored }
    }

    func store(_ response: any Response) {
        lock.withLock { stored = response }
    }
}

/// The pages of a `Link` header.
struct GithubLink: Sendable, Equatable {
    var next: Int?
    var prev: Int?
    var last: Int?

    init(header: String?) {
        // `<url>; rel="next", <url>; rel="last"`: the URLs may hold commas, so split on `<`.
        for link in (header ?? "").split(separator: "<") {
            let parts = link.split(separator: ">", maxSplits: 1)
            guard parts.count == 2,
                  let page = URLComponents(string: String(parts[0]))?.queryItems?
                  .first(where: { $0.name == "page" })?.value.flatMap({ Int($0) })
            else { continue }

            if parts[1].contains("rel=\"next\"") {
                next = page
            } else if parts[1].contains("rel=\"prev\"") {
                prev = page
            } else if parts[1].contains("rel=\"last\"") {
                last = page
            }
        }
    }

    /// The page information of a list read from the provider.
    func pagination<T: Decodable & Sendable>(
        _ data: [T],
        page: Int?,
        perPage: Int?
    ) -> Pagination<T> {
        let current = page ?? 1
        return Pagination(
            data: data,
            xTotal: nil,
            xTotalPages: last ?? (next == nil ? current : nil),
            xPrevPage: prev,
            xPerPage: perPage ?? GithubAPI.defaultPageSize,
            xPage: current,
            xNextPage: next
        )
    }
}

extension Pagination {
    /// Cuts one page out of every item, for the lists GitHub cannot search.
    static func slicing(_ items: [T], page: Int?, perPage: Int?) -> Pagination<T> {
        let size = min(max(perPage ?? GithubAPI.defaultPageSize, 1), GithubAPI.maximumPageSize)
        let current = max(page ?? 1, 1)
        let pages = max((items.count + size - 1) / size, 1)
        let start = (min(current, pages + 1) - 1) * size
        return Pagination(
            data: Array(items.dropFirst(start).prefix(size)),
            xTotal: items.count,
            xTotalPages: pages,
            xPrevPage: current > 1 ? current - 1 : nil,
            xPerPage: size,
            xPage: current,
            xNextPage: current < pages ? current + 1 : nil
        )
    }
}
