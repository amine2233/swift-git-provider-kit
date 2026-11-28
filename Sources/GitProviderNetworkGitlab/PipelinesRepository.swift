import Foundation
import GitProviderModel
import GitProviderNetwork
@preconcurrency import NetworkingMiddle

/// A protocol defining the methods for fetching pipelines from a repository.
/// https://docs.gitlab.com/api/pipelines
public protocol PipelinesRepository: Sendable {
    /// List pipelines in a project.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Pipelines` objects.
    /// - Throws: An error if the operation fails.
    func pipelines(
        forProjectWithID id: Int,
        queryParameters: QueryParametersPipelines?
    ) async throws -> Pagination<Pipelines>

    /// Get one pipeline from a project.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - pipelineID: The pipeline ID.
    /// - Returns: An pagination object with array of `Pipeline` objects.
    /// - Throws: An error if the operation fails.
    func pipeline(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> Pipeline

    /// Get the latest pipeline for the most recent commit on a specific ref in a project. If no pipeline
    /// exists for the commit, a 403 status code is returned.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    /// - Returns: An pagination object of `Pipeline` objects.
    /// - Throws: An error if the operation fails.
    func latest(
        forProjectWithID id: Int
    ) async throws -> Pipeline

    /// Get a pipeline’s test report.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - pipelineID: The pipeline ID.
    /// - Returns: An object with `TestReport` object.
    /// - Throws: An error if the operation fails.
    func testReport(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> TestReport

    /// Get a pipeline’s test report summary.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - pipelineID: The pipeline ID.
    /// - Returns: An object with `ReportSummary` object.
    /// - Throws: An error if the operation fails.
    func testReportSummary(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> ReportSummary

    /// Retry failed or canceled jobs in a pipeline. If there are no failed or canceled jobs in the pipeline,
    /// calling this endpoint has no effect.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - pipelineID: The pipeline ID.
    /// - Returns: An object with `Pipeline` object.
    /// - Throws: An error if the operation fails.
    func retry(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> Pipeline

    /// Cancel a pipeline’s jobs.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - pipelineID: The pipeline ID.
    /// - Returns: An object with `Pipeline` object.
    /// - Throws: An error if the operation fails.
    func cancel(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> Pipeline

    /// Deleting a pipeline expires all pipeline caches, and deletes all immediately related objects, such as
    /// builds, logs, artifacts, and triggers. This action cannot be undone.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - pipelineID: The pipeline ID.
    /// - Throws: An error if the operation fails.
    func delete(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws

    /// Create a new pipeline.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - requestBody: The request body
    /// - Returns: An object with `Pipeline` object.
    /// - Throws: An error if the operation fails.
    func create(
        forProjectWithID id: Int,
        requestBody: PipelineCreateRequest
    ) async throws -> Pipeline

    /// update the pipeline.
    ///
    /// - Parameters:
    ///   - id: The project ID.
    ///   - pipelineID: The pipeline ID.
    ///   - requestBody: The request body.
    /// - Returns: An object with `Pipeline` object.
    /// - Throws: An error if the operation fails.
    func update(
        forProjectWithID id: Int,
        pipelineID: Int,
        requestBody: PipelineUpdateRequest
    ) async throws -> Pipeline
}

/// A factory that creates instances of `GroupsRepository`.
public enum PipelinesRepositoryFactory {
    /// Creates and returns an instance of `ProjectsRepository`.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `PipelinesRepository`.
    public static func make(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> PipelinesRepository {
        PipelinesRepositoryDefault(
            baseURL: baseURL,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct PipelinesRepositoryDefault: PipelinesRepository {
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

    func pipelines(
        forProjectWithID id: Int,
        queryParameters: QueryParametersPipelines?
    ) async throws -> Pagination<Pipelines> {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines".replacingOccurrences(of: ":id", with: "\(id)"),
                method: .get,
                parameters: queryParameters.map { RequestParametersFactory.queryEncodableParameters($0) }
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .pagination([Pipelines].self, using: jsonDecoder)
    }

    func pipeline(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> Pipeline {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines/:pipeline_id"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":pipeline_id", with: "\(pipelineID)"),
                method: .get
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Pipeline.self, using: jsonDecoder)
    }

    func latest(
        forProjectWithID id: Int
    ) async throws -> Pipeline {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines/latest".replacingOccurrences(of: ":id", with: "\(id)"),
                method: .get
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Pipeline.self, using: jsonDecoder)
    }

    func testReport(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> TestReport {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines/:pipeline_id/test_report"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":pipeline_id", with: "\(pipelineID)"),
                method: .get
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(TestReport.self, using: jsonDecoder)
    }

    func testReportSummary(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> ReportSummary {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines/:pipeline_id/test_report_summary"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":pipeline_id", with: "\(pipelineID)"),
                method: .get
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(ReportSummary.self, using: jsonDecoder)
    }

    func retry(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> Pipeline {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines/:pipeline_id/retry"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":pipeline_id", with: "\(pipelineID)"),
                method: .post
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Pipeline.self, using: jsonDecoder)
    }

    func cancel(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws -> Pipeline {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines/:pipeline_id/cancel"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":pipeline_id", with: "\(pipelineID)"),
                method: .post
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Pipeline.self, using: jsonDecoder)
    }

    func delete(
        forProjectWithID id: Int,
        pipelineID: Int
    ) async throws {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines/:pipeline_id/cancel"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":pipeline_id", with: "\(pipelineID)"),
                method: .delete
            )
        )
        try response
            .validateToken(using: jsonDecoder)
            .validate()
    }

    func create(
        forProjectWithID id: Int,
        requestBody: PipelineCreateRequest
    ) async throws -> Pipeline {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipeline".replacingOccurrences(of: ":id", with: "\(id)"),
                method: .post,
                body: RequestBodyFactory.encodableBody(model: requestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Pipeline.self, using: jsonDecoder)
    }

    func update(
        forProjectWithID id: Int,
        pipelineID: Int,
        requestBody: PipelineUpdateRequest
    ) async throws -> Pipeline {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "projects/:id/pipelines/:pipeline_id/metadata"
                    .replacingOccurrences(of: ":id", with: "\(id)")
                    .replacingOccurrences(of: ":pipeline_id", with: "\(pipelineID)"),
                method: .put,
                body: RequestBodyFactory.encodableBody(model: requestBody)
            )
        )
        return try response
            .validateToken(using: jsonDecoder)
            .validate()
            .decode(Pipeline.self, using: jsonDecoder)
    }
}
