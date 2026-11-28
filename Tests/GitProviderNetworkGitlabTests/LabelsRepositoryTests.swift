import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class LabelsRepositoryTests: XCTestCase {
    let session = URLSession.shared

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_labels() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = LabelsRepositoryFactory.makeGitlab(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.labels(
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 5)
    }

    func test_request_projects_label() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = LabelsRepositoryFactory.makeGitlab(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.label(
            labelId: "1",
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.name, "bug")
    }

    func test_request_label_create() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = LabelsRepositoryFactory.makeGitlab(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.create(
            requestBody: .init(
                name: "feature",
                color: "#FF0000",
                description: "any",
                priority: 10
            )
        )

        // then
        XCTAssertEqual(result.name, "feature")
    }

    func test_request_label_update() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = LabelsRepositoryFactory.makeGitlab(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.update(
            labelId: "1",
            requestBody: .init(
                name: "docs",
                color: "#FF0000",
                description: "any",
                priority: 8
            )
        )

        // then
        XCTAssertEqual(result.name, "docs")
    }

    func test_request_release_delete() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = LabelsRepositoryFactory.makeGitlab(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        try await repository.delete(
            labelId: "1"
        )

        // then
    }

    // TODO: can't test error handling actually
    func xtest_request_whenUnauthorized_throw_error() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = LabelsRepositoryFactory.makeGitlab(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.labels(
            queryParameters: nil
        )

        // then
    }
}
