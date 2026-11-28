import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class NotesMergeRequestRepositoryTests: XCTestCase {
    let session = URLSession.shared

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_note_merge_request_list() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = NotesMergeRequestRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.list(
            mergeRequestIID: 1,
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 1)
    }

    func test_request_note_merge_request_get() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = NotesMergeRequestRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.get(
            mergeRequestIID: 1,
            objectID: 1
        )

        // then
        XCTAssertEqual(result.id, 1)
    }

    func test_request_note_merge_request_create() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = NotesMergeRequestRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )
        let result = try await repository.create(
            mergeRequestIID: 1,
            requestBody: .create(body: "any")
        )

        // then
        XCTAssertEqual(result.id, 1)
    }

    func test_request_note_merge_request_delete() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = NotesMergeRequestRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )

        try await repository.delete(
            mergeRequestIID: 1,
            objectID: 1
        )
    }

    func test_request_note_merge_request_update() async throws {
        // given
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        // when
        let repository = NotesMergeRequestRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: networkProvider
        )

        let result = try await repository.update(
            mergeRequestIID: 1,
            objectID: 1,
            requestBody: .update(body: "any")
        )

        // then
        XCTAssertEqual(result.body, "any")
    }
}
