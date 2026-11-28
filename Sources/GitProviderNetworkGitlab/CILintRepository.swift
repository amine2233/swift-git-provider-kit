import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

/// A protocol defining the methods for performing CI linting operations.
/// https://docs.gitlab.com/api/lint/
public protocol CILintRepository: Sendable {
    /// Performs a CI lint operation using the provided parameters.
    ///
    /// - Parameters:
    ///   - id: The identifier for the CI lint request.
    ///   - lintRequestBody: The body of the lint request containing lint details.
    ///   - queryParameters: Optional query parameters to refine the lint request.
    /// - Returns: A `CILint` object representing the result of the lint operation.
    /// - Throws: An error if the operation fails.
    func ciLint(
        id: String,
        lintRequestBody: LintRequest,
        queryParameters: QueryParametersLint?
    ) async throws -> CILint
}

/// A factory that creates instances of `ProjectsRepository`.
public enum CILintRepositoryFactory {
    /// Creates and returns an instance of `ProjectsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `CILintRepository`.
    public static func make(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> CILintRepository {
        CILintRepositoryDefault(
            baseURL: baseURL,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct CILintRepositoryDefault: CILintRepository {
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

    func ciLint(
        id: String,
        lintRequestBody: LintRequest,
        queryParameters: QueryParametersLint?
    ) async throws -> CILint {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/ci/lint".replacingOccurrences(of: ":id", with: id),
                method: .post,
                parameters: queryParameters
                    .map { RequestParametersFactory.queryEncodableParameters($0) },
                body: RequestBodyFactory.encodableBody(model: lintRequestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(CILint.self, using: jsonDecoder)
    }
}
