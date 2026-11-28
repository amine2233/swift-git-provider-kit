import Foundation
import GitProviderModel
import GitProviderNetwork
@preconcurrency import NetworkingMiddle

/// A protocol defining the methods for fetching projects from a repository.
/// https://docs.gitlab.com/api/projects/
public protocol ProjectsRepository: Sendable {
    /// Fetches the list of projects using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - accessToken: The access token for authorization.
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Project` objects.
    /// - Throws: An error if the operation fails.
    func projects(
        queryParameters: QueryParametersProjects?
    ) async throws -> Pagination<Project>

    /// Fetches the list of projects for a specific user using the provided access token and optional query
    /// parameters.
    ///
    /// - Parameters:
    ///   - user: The user ID or username.
    ///   - accessToken: The access token for authorization.
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Project` objects.
    /// - Throws: An error if the operation fails.
    func projects(
        forUser user: String,
        queryParameters: QueryParametersProjects?
    ) async throws -> Pagination<Project>
}

/// A factory that creates instances of `ProjectsRepository`.
public enum ProjectsRepositoryFactory {
    /// Creates and returns an instance of `ProjectsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `ProjectsRepository`.
    public static func make(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> ProjectsRepository {
        ProjectsRepositoryDefault(
            baseURL: baseURL,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct ProjectsRepositoryDefault: ProjectsRepository {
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

    func projects(
        queryParameters: QueryParametersProjects?
    ) async throws -> Pagination<Project> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects",
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .pagination([Project].self, using: jsonDecoder)
    }

    func projects(
        forUser user: String,
        queryParameters: QueryParametersProjects?
    ) async throws -> Pagination<Project> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "users/:user/projects".replacingOccurrences(of: ":user", with: user),
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .pagination([Project].self, using: jsonDecoder)
    }
}
