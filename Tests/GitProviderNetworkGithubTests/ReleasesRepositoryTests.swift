import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGithub
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class ReleasesRepositoryTests: XCTestCase {
    let session = URLSession.shared

    func repository(
        projectID: Int = 1,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        jsonEncoder: JSONEncoder = JSONEncoder()
    ) -> ReleasesRepository {
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        return ReleasesRepositoryFactory.makeGithub(
            baseURL: "https://api.github.com",
            owner: "amine2233",
            repo: "swift-github-open-api",
            jsonDecoder: jsonDecoder,
            jsonEncoder: jsonEncoder,
            networkProvider: networkProvider
        )
    }

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_releases() async throws {
        // given
        let repository = repository()

        // when
        let result = try await repository.releases(
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 1)
    }

    func test_request_projects_release() async throws {
        // given
        let repository = repository()

        // when
        let result = try await repository.release(
            tagName: "308507197",
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.tagName, "0.0.1")
    }

    func test_request_projects_release_by_tag() async throws {
        // given
        let repository = repository()

        // when
        let result = try await repository.release(
            tagName: "0.0.1",
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.tagName, "0.0.1")
    }

    func test_request_release_create() async throws {
        // given
        let repository = repository()

        // when
        let result = try await repository.create(
            requestBody: .create(
                name: "v0.0.1",
                tagInfo: ReleaseRequestTagInfo(tagName: "0.0.1", tagMessage: "any", ref: "main"),
                description: "any",
                milestones: nil,
                assets: nil
            )
        )

        // then
        XCTAssertEqual(result.tagName, "0.0.1")
    }

    func test_request_release_update() async throws {
        // given
        let repository = repository()
        let tagID = "308507197"

        // when
        let result = try await repository.update(
            tagName: tagID,
            requestBody: .update(
                name: "v0.0.1",
                tagName: "0.0.1",
                description: "any",
                milestones: nil,
                releasedAt: nil
            )
        )

        // then
        XCTAssertEqual(result.tagName, "0.0.1")
    }

    func test_request_release_delete() async throws {
        // given
        let repository = repository()

        // when
        let result = try await repository.delete(
            tagName: "308507197"
        )

        // then
        XCTAssertNil(result)
    }
}
