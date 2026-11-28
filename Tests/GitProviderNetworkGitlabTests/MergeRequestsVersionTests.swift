import GitProviderModel
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class MergeRequestsVersionTests: XCTestCase {
    let session = URLSession.shared

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_merge_request_versions() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = MergeRequestsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.versions(
            forProjectWithID: 1,
            mergeRequestIID: 1
        )

        // then
        XCTAssertEqual(result.data.count, 1)
    }

    func test_request_merge_request_version() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = MergeRequestsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.version(
            forProjectWithID: 1,
            mergeRequestIID: 1,
            versionID: 1,
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.id, 1)
    }
}
