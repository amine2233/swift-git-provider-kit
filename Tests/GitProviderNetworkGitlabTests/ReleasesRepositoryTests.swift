import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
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

        return ReleasesRepositoryFactory.makeGitlab(
            baseURL: "https://gitlab.com/api/v4",
            projectID: projectID,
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
        XCTAssertEqual(result.data.count, 2)
    }

    func test_request_projects_release() async throws {
        // given
        let repository = repository()

        // when
        let result = try await repository.release(
            tagName: "any",
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.tagName, "v0.1")
    }

    func test_request_release_create() async throws {
        // given
        let repository = repository()

        // when
        let result = try await repository.create(
            requestBody: .create(
                name: "any",
                tagInfo: ReleaseRequestTagInfo(tagName: "any", tagMessage: "any", ref: "any"),
                description: "any",
                milestones: nil,
                assets: nil
            )
        )

        // then
        XCTAssertEqual(result.tagName, "v0.3")
    }

    func test_request_release_update() async throws {
        // given
        let repository = repository()
        let tagName = "any"

        // when
        let result = try await repository.update(
            tagName: tagName,
            requestBody: .update(
                name: "any",
                tagName: tagName,
                description: "any",
                milestones: nil,
                releasedAt: nil
            )
        )

        // then
        XCTAssertEqual(result.tagName, "v0.1")
    }

    func test_request_release_delete() async throws {
        // given
        let repository = repository()

        // when
        let result = try await repository.delete(
            tagName: "any"
        )

        // then
        XCTAssertEqual(result?.tagName, "v0.1")
    }
}
