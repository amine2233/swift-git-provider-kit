import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

/// A protocol defining the methods for releases repository.
/// https://docs.gitlab.com/api/tags/
public protocol MergeRequestsRepository: Sendable {
    /// Get a list of merge request diff versions..
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - mergeRequestIID: The merge request ID.
    /// - Returns: An pagination object with array of `Tag` objects.
    /// - Throws: An error if the operation fails.
    func versions(
        forProjectWithID id: Int,
        mergeRequestIID: Int
    ) async throws -> Pagination<MergeRequestVersion>

    /// Get a single merge request diff version.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - mergeRequestIID: The merge request ID.
    ///   - versionID: The version ID.
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An object with `Tag` objects.
    /// - Throws: An error if the operation fails.
    func version(
        forProjectWithID id: Int,
        mergeRequestIID: Int,
        versionID: Int,
        queryParameters: QueryParametersMergeRequestVersion?
    ) async throws -> MergeRequestVersion
}

/// A factory that creates instances of `MergeRequestsRepository`.
public enum MergeRequestsRepositoryFactory {
    /// Creates and returns an instance of `Repository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `Repository`.
    public static func make(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> MergeRequestsRepository {
        MergeRequestsRepositoryDefault(
            baseURL: baseURL,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct MergeRequestsRepositoryDefault: MergeRequestsRepository {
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

    func versions(
        forProjectWithID id: Int,
        mergeRequestIID: Int
    ) async throws -> GitProviderModel.Pagination<GitProviderModel.MergeRequestVersion> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/merge_requests/:merge_request_iid/versions"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":merge_request_iid", with: "\(mergeRequestIID)"),
                method: .get
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .pagination([MergeRequestVersion].self, using: jsonDecoder)
    }

    func version(
        forProjectWithID id: Int,
        mergeRequestIID: Int,
        versionID: Int,
        queryParameters: QueryParametersMergeRequestVersion?
    ) async throws -> GitProviderModel.MergeRequestVersion {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/merge_requests/:merge_request_iid/versions/:version_id"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":merge_request_iid", with: "\(mergeRequestIID)")
                    .replacingOccurrences(of: ":version_id", with: "\(versionID)"),
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(MergeRequestVersion.self, using: jsonDecoder)
    }
}
