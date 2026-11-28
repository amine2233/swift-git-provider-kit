import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGithub
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class LabelsRepositoryTests: XCTestCase {
    let session = URLSession.shared

    private func sut(
        owner: String = "amine2233",
        repo: String = "swift-github-open-api"
    ) -> LabelsRepository {
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        return LabelsRepositoryFactory.makeGithub(
            baseURL: "https://api.github.com",
            owner: owner,
            repo: repo,
            networkProvider: networkProvider
        )
    }

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_labels() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.labels(
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 9)
    }

    func test_request_projects_label() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.label(
            labelId: "bug_test",
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.name, "bug_test")
    }

    func test_request_label_create() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.create(
            requestBody: .init(
                name: "bug_test",
                color: "f29513",
                description: "Something isn't working",
                priority: 10
            )
        )

        // then
        XCTAssertEqual(result.name, "bug_test")
        XCTAssertEqual(result.color, "f29513")
        XCTAssertEqual(result.description, "Something isn't working")
    }

    func test_request_label_update() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.update(
            labelId: "bug_test",
            requestBody: .init(
                name: "bug :bug:",
                color: "b01f26",
                description: "Small bug fix required",
                priority: 8
            )
        )

        // then
        XCTAssertEqual(result.name, "bug :bug:")
        XCTAssertEqual(result.color, "b01f26")
        XCTAssertEqual(result.description, "Small bug fix required")
    }

    func test_request_release_delete() async throws {
        // given
        let repository = sut()

        // when
        try await repository.delete(
            labelId: "bug_test"
        )

        // then
    }

    // TODO: can't test error handling actually
    func xtest_request_whenUnauthorized_throw_error() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.labels(
            queryParameters: nil
        )

        // then
    }
}
