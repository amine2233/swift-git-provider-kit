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

    func create(
        requestBody: LabelRequest?
    ) async throws -> Label {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/labels".replacingOccurrences(of: ":id", with: "\(projectID)"),
                method: .post,
                body: RequestBodyFactory.encodableBody(model: requestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Label.self, using: jsonDecoder)
    }

    func update(
        labelId: String,
        requestBody: UpdateLabelRequest?
    ) async throws -> Label {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/labels/:label_id"
                    .replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":label_id", with: labelId),
                method: .put,
                body: RequestBodyFactory.encodableBody(model: requestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Label.self, using: jsonDecoder)
    }

    func delete(
        labelId: String
    ) async throws {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/labels/:label_id"
                    .replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":label_id", with: labelId),
                method: .delete
            )
        )
        try response
            .validateToken(using: jsonDecoder)
            .validate()
    }

    func labels(
        queryParameters: QueryParametersLabel?
    ) async throws -> Pagination<Label> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/labels".replacingOccurrences(of: ":id", with: "\(projectID)"),
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .pagination([Label].self, using: jsonDecoder)
    }

    func label(
        labelId: String,
        queryParameters: QueryParametersLabel?
    ) async throws -> Label {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/labels/:label_id".replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":label_id", with: labelId),
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Label.self, using: jsonDecoder)
    }
}
