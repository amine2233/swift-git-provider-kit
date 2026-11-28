import GitProviderModel
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class GroupsRepositoryTests: XCTestCase {
    let session = URLSession.shared

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_groups() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = GroupsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.groups(
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 1)
    }

    func test_request_groups_projects() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = GroupsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            networkProvider: networkProvider
        )
        let result = try await repository.projects(
            groupID: 1,
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 1)
    }
}
