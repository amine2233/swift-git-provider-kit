import GitProviderModel
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class GitlabNetworkTests: XCTestCase {
    let session = URLSession.shared

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_pipelines() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.pipelines(
            forProjectWithID: 1,
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 2)
    }

    func test_request_pipeline() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.pipeline(
            forProjectWithID: 1,
            pipelineID: 1
        )

        // then
        XCTAssertEqual(result.projectID, 21)
    }

    func test_request_latest() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.latest(
            forProjectWithID: 1
        )

        // then
        XCTAssertEqual(result.projectID, 21)
    }

    func test_request_test_report() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.testReport(
            forProjectWithID: 1,
            pipelineID: 1
        )

        // then
        XCTAssertEqual(result.totalTime, 5)
    }

    func test_request_report_summary() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.testReportSummary(
            forProjectWithID: 1,
            pipelineID: 1
        )

        // then
        XCTAssertEqual(result.total.count, 3_363)
    }

    func test_request_create() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.create(
            forProjectWithID: 1,
            requestBody: .init(
                ref: nil,
                variables: nil,
                inputs: nil
            )
        )

        // then
        XCTAssertEqual(result.id, 61)
    }

    func test_request_retry() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.retry(
            forProjectWithID: 1,
            pipelineID: 1
        )

        // then
        XCTAssertEqual(result.id, 46)
    }

    func test_request_cancel() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.cancel(
            forProjectWithID: 1,
            pipelineID: 1
        )

        // then
        XCTAssertEqual(result.id, 46)
    }

    func test_request_update() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.update(
            forProjectWithID: 1,
            pipelineID: 1,
            requestBody: .init(
                name: "Some new pipeline name"
            )
        )

        // then
        XCTAssertEqual(result.id, 46)
        XCTAssertEqual(result.name, "Some new pipeline name")
    }

    func test_request_delete() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = PipelinesRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )

        try await repository.delete(
            forProjectWithID: 1,
            pipelineID: 1
        )

        // then
    }
}
