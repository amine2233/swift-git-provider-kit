import Foundation
import GitProviderModel
import GitProviderNetwork
@preconcurrency import NetworkingMiddle

/// A protocol defining the methods for fetching groups from a repository.
/// https://docs.gitlab.com/api/groups/
public protocol GroupsRepository: Sendable {
    /// Fetches the list of groups using the provided access token and optional query parameters.
    ///
    /// - Parameters:
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Groups` objects.
    /// - Throws: An error if the operation fails.
    func groups(
        queryParameters: QueryParametersGroups?
    ) async throws -> Pagination<Groups>

    /// Fetches the list of projects for a specific user using the provided access token and optional query
    /// parameters.
    ///
    /// - Parameters:
    ///   - id: The group ID.
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Project` objects.
    /// - Throws: An error if the operation fails.
    func projects(
        groupID id: Int,
        queryParameters: QueryParametersGroups?
    ) async throws -> Pagination<Project>
}

/// A factory that creates instances of `GroupsRepository`.
public enum GroupsRepositoryFactory {
    /// Creates and returns an instance of `ProjectsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `GroupsRepository`.
    public static func make(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> GroupsRepository {
        GroupsRepositoryDefault(
            baseURL: baseURL,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct GroupsRepositoryDefault: GroupsRepository {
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

    func groups(
        queryParameters: QueryParametersGroups?
    ) async throws -> Pagination<Groups> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "groups",
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .pagination([Groups].self, using: jsonDecoder)
    }

    func projects(
        groupID id: Int,
        queryParameters: QueryParametersGroups?
    ) async throws -> Pagination<Project> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "groups/:id/projects".replacingOccurrences(of: ":id", with: "\(id)"),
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
