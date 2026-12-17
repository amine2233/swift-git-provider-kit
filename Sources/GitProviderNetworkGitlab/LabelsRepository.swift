import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

/// A factory that creates instances of `LabelsRepository`.
extension LabelsRepositoryFactory {
    /// Creates and returns an instance of `LabelsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The GitLab project id
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `ReleasesRepository`.
    public static func makeGitlab(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> LabelsRepository {
        LabelsRepositoryDefault(
            baseURL: baseURL,
            projectID: projectID,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

/// https://docs.gitlab.com/api/labels
private struct LabelsRepositoryDefault: LabelsRepository {
    private let projectID: Int
    private let baseURL: String
    private let networkProvider: any NetworkProvider
    private let jsonDecoder: JSONDecoder

    init(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) {
        self.baseURL = baseURL
        self.projectID = projectID
        self.networkProvider = networkProvider
        self.jsonDecoder = jsonDecoder
    }

    private var api: GitlabAPI {
        GitlabAPI(baseURL: baseURL, jsonDecoder: jsonDecoder, networkProvider: networkProvider)
    }

    private var path: String {
        "projects/\(projectID)/labels"
    }

    private func path(labelId: String) -> String {
        "\(path)/\(GitlabAPI.escape(labelId))"
    }

    func create(
        requestBody: LabelRequest?
    ) async throws -> Label {
        try await api.decode(
            Label.self,
            .post,
            path,
            body: RequestBodyFactory.encodableBody(model: requestBody)
        )
    }

    func update(
        labelId: String,
        requestBody: UpdateLabelRequest?
    ) async throws -> Label {
        try await api.decode(
            Label.self,
            .put,
            path(labelId: labelId),
            body: RequestBodyFactory.encodableBody(model: requestBody)
        )
    }

    func delete(
        labelId: String
    ) async throws {
        try await api.send(.delete, path(labelId: labelId))
    }

    func labels(
        queryParameters: QueryParametersLabel?
    ) async throws -> Pagination<Label> {
        try await api.page(Label.self, path, query: query(queryParameters))
    }

    func label(
        labelId: String,
        queryParameters: QueryParametersLabel?
    ) async throws -> Label {
        try await api.send(.get, path(labelId: labelId), query: query(queryParameters))
            .decode(Label.self, using: jsonDecoder)
    }

    private func query(_ queryParameters: QueryParametersLabel?) -> [(String, String?)] {
        [
            ("with_counts", queryParameters?.withCounts.map { "\($0)" }),
            ("include_ancestor_groups", queryParameters?.includeAncestorGroups.map { "\($0)" }),
            ("search", queryParameters?.search),
            ("page", queryParameters?.page.map(String.init)),
            ("per_page", queryParameters?.perPage.map(String.init))
        ]
    }
}
