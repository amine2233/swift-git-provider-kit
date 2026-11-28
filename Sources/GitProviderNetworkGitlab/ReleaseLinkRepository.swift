import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension ReleaseLinkRepositoryFactory {
    /// Creates and returns an instance of `ProjectsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The project ID.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `ReleasesRepository`.
    public static func makeGitlab(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> ReleaseLinkRepository {
        ReleaseLinkRepositoryDefault(
            baseURL: baseURL,
            projectID: projectID,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct ReleaseLinkRepositoryDefault: ReleaseLinkRepository {
    private let baseURL: String
    private let projectID: Int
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
        requestBody: ReleaseLinkRequest
    ) async throws -> ReleaseLinkResponse {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/releases/:tag_name/assets/links"
                    .replacingOccurrences(of: ":id", with: "\(projectID)")
                    .replacingOccurrences(of: ":tag_name", with: requestBody.tagName),
                method: .post,
                body: RequestBodyFactory.encodableBody(model: requestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(ReleaseLinkResponse.self, using: jsonDecoder)
    }
}
