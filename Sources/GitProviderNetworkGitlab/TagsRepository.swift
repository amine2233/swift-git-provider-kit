import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

/// A protocol defining the methods for releases repository.
/// https://docs.gitlab.com/api/tags/
public protocol TagsRepository: Sendable {
    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - requestBody: The body to request.
    /// - Returns: An object with `Tag` objects.
    /// - Throws: An error if the operation fails.
    func create(
        forProjectWithID id: Int,
        requestBody: TagRequest?
    ) async throws -> Tag

    /// Fetches the list of projects for a specific user using the provided access token and optional query
    /// parameters.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - tagName: The tag name
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Throws: An error if the operation fails.
    func delete(
        forProjectWithID id: Int,
        tagName: String
    ) async throws

    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Tag` objects.
    /// - Throws: An error if the operation fails.
    func tags(
        forProjectWithID id: Int,
        queryParameters: QueryParametersTag?
    ) async throws -> Pagination<Tag>

    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - tagName: The tag name
    /// - Returns: An object with `Tag` objects.
    /// - Throws: An error if the operation fails.
    func tag(
        forProjectWithID id: Int,
        tagName: String
    ) async throws -> Tag
}

/// A factory that creates instances of `TagsRepository`.
public enum TagsRepositoryFactory {
    /// Creates and returns an instance of `TagsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `TagsRepository`.
    public static func make(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> TagsRepository {
        TagsRepositoryDefault(
            baseURL: baseURL,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct TagsRepositoryDefault: TagsRepository {
    private let baseURL: String
    private let networkProvider: any NetworkProvider
    private let jsonDecoder: JSONDecoder

    init(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) {
        self.baseURL = baseURL
        self.networkProvider = networkProvider
        self.jsonDecoder = jsonDecoder
    }

    func create(
        forProjectWithID id: Int,
        requestBody: TagRequest?
    ) async throws -> Tag {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/repository/tags".replacingOccurrences(of: ":id", with: "\(id)"),
                method: .post,
                body: RequestBodyFactory.encodableBody(model: requestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Tag.self, using: jsonDecoder)
    }

    func delete(
        forProjectWithID id: Int,
        tagName: String
    ) async throws {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/repository/tags/:tag_name"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":tag_name", with: tagName),
                method: .delete
            )
        )
        try response
            .validateToken(using: jsonDecoder)
            .validate()
    }

    func tags(
        forProjectWithID id: Int,
        queryParameters: QueryParametersTag?
    ) async throws -> Pagination<Tag> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/repository/tags".replacingOccurrences(of: ":id", with: "\(id)"),
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .pagination([Tag].self, using: jsonDecoder)
    }

    func tag(
        forProjectWithID id: Int,
        tagName: String
    ) async throws -> Tag {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/repository/tags/:tag_name"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":tag_name", with: tagName),
                method: .get
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Tag.self, using: jsonDecoder)
    }
}
