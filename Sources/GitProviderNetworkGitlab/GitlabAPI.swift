import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Sends the requests of the repositories and turns every HTTP error status into a
/// ``GitProviderNetworkError``.
struct GitlabAPI: Sendable {
    let baseURL: String
    let jsonDecoder: JSONDecoder
    let networkProvider: any NetworkProvider

    @discardableResult
    func send(
        _ method: HTTPMethod,
        _ path: String,
        query: [(String, String?)] = [],
        body: (any RequestBody)? = nil
    ) async throws -> any Response {
        let items = query.compactMap { name, value in value.map { (name, $0) } }
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: path,
                method: method,
                parameters: items.isEmpty ? nil : StrictQueryParameters(items: items),
                body: body
            )
        )
        if let error = response.error {
            throw error
        }
        guard (200 ..< 300).contains(response.statusCode) else {
            throw GitProviderNetworkError.httpStatus(
                response.statusCode,
                message: Self.errorMessage(response.body)
            )
        }

        return response
    }

    func decode<Model: Decodable>(
        _ type: Model.Type,
        _ method: HTTPMethod,
        _ path: String,
        body: (any RequestBody)? = nil
    ) async throws -> Model {
        try await send(method, path, body: body).decode(type, using: jsonDecoder)
    }

    func page<Model: Decodable & Sendable>(
        _ type: Model.Type,
        _ path: String,
        query: [(String, String?)]
    ) async throws -> Pagination<Model> {
        try await send(.get, path, query: query).pagination([Model].self, using: jsonDecoder)
    }

    /// Percent encodes one path component, slashes included.
    static func escape(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .unreserved) ?? value
    }

    /// GitLab reports errors as `{"message": …}` or `{"error": …, "error_description": …}`, where the
    /// message is a string, a list or a dictionary of field errors.
    private static func errorMessage(_ body: Data?) -> String? {
        guard let body,
              let json = try? JSONSerialization.jsonObject(with: body) as? [String: Any]
        else { return nil }

        let parts = ["message", "error", "error_description"].compactMap { key in
            json[key].map(describe)
        }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }

    private static func describe(_ value: Any) -> String {
        switch value {
        case let list as [Any]:
            list.map(describe).joined(separator: ", ")
        case let fields as [String: Any]:
            fields.sorted { $0.key < $1.key }
                .map { "\($0.key) \(describe($0.value))" }
                .joined(separator: ", ")
        default:
            "\(value)"
        }
    }
}

/// Query items where every reserved character is encoded: `URLComponents` leaves `+` as is, which the
/// server reads as a space.
private struct StrictQueryParameters: RequestParameters {
    let items: [(String, String)]

    func apply(urlRequest: URLRequest) throws -> URLRequest {
        var request = urlRequest
        guard let url = request.url,
              var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        else { return urlRequest }

        components.percentEncodedQueryItems = (components.percentEncodedQueryItems ?? []) + items.map {
            URLQueryItem(name: GitlabAPI.escape($0.0), value: GitlabAPI.escape($0.1))
        }
        request.url = components.url
        return request
    }
}

extension CharacterSet {
    fileprivate static let unreserved = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    )
}
