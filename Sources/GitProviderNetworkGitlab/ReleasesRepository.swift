import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension ReleasesRepositoryFactory {
    /// Creates and returns an instance of `ProjectsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The project ID.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - jsonEncoder: The JSON encoder to encode the API body. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `ReleasesRepository`.
    public static func makeGitlab(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        jsonEncoder: JSONEncoder = JSONEncoder(),
        networkProvider: any NetworkProvider
    ) -> ReleasesRepository {
        ReleasesRepositoryDefault(
            baseURL: baseURL,
            projectID: projectID,
            jsonDecoder: jsonDecoder,
            jsonEncoder: jsonEncoder,
            networkProvider: networkProvider
        )
    }
}

private struct ReleasesRepositoryDefault: ReleasesRepository {
    private let baseURL: String
    private let projectID: Int
    private let networkProvider: any NetworkProvider
    private let jsonDecoder: JSONDecoder
    private let jsonEncoder: JSONEncoder

    init(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        jsonEncoder: JSONEncoder = JSONEncoder(),
        networkProvider: any NetworkProvider
    ) {
        self.baseURL = baseURL
        self.projectID = projectID
        self.networkProvider = networkProvider
        self.jsonDecoder = jsonDecoder
        self.jsonEncoder = jsonEncoder
    }

    func create(
        requestBody: ReleaseRequest?
    ) async throws -> Release {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/releases".replacingOccurrences(of: ":id", with: "\(projectID)"),
                method: .post,
                body: RequestBodyFactory.encodableBody(
                    model: requestBody,
                    encoder: jsonEncoder
                )
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Release.self, using: jsonDecoder)
    }

    func update(
        tagName: String,
        requestBody: ReleaseRequest?
    ) async throws -> Release {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/releases/:tag_name".replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":tag_name", with: tagName),
                method: .put,
                body: RequestBodyFactory.encodableBody(
                    model: requestBody,
                    encoder: jsonEncoder
                )
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Release.self, using: jsonDecoder)
    }

    func delete(
        tagName: String
    ) async throws -> Release? {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/releases/:tag_name".replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":tag_name", with: tagName),
                method: .delete
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Release.self, using: jsonDecoder)
    }

    func releases(
        queryParameters: QueryParametersRelease?
    ) async throws -> Pagination<Release> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/releases".replacingOccurrences(of: ":id", with: "\(projectID)"),
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .pagination([Release].self, using: jsonDecoder)
    }

    func release(
        tagName: String,
        queryParameters: QueryParametersRelease?
    ) async throws -> Release {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/releases/:tag_name".replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":tag_name", with: tagName),
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Release.self, using: jsonDecoder)
    }
}
