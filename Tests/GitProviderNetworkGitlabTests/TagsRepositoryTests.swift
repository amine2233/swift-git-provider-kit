import GitProviderModel
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class TagsRepositoryTests: XCTestCase {
    let session = URLSession.shared

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_tags() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = TagsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.tags(
            forProjectWithID: 1,
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 1)
    }

    func test_request_tag() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = TagsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.tag(
            forProjectWithID: 1,
            tagName: "any"
        )

        // then
        XCTAssertEqual(result.name, "v5.0.0")
    }

    func test_request_tag_create() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = TagsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.create(
            forProjectWithID: 1,
            requestBody: .init(
                tagName: "any",
                ref: "any",
                message: nil
            )
        )

        // then
        XCTAssertEqual(result.name, "v1.0.0")
    }

    func test_request_tag_delete() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = TagsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )

        try await repository.delete(
            forProjectWithID: 1,
            tagName: "any"
        )
    }
}
