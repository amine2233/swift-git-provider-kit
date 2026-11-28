import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGithub
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class NotesMergeRequestRepositoryTests: XCTestCase {
    let session = URLSession.shared

    private let pullNumber = 13
    private let commentID = 4_764_823_539

    private func sut(
        owner: String = "amine2233",
        repo: String = "StateMachine"
    ) -> NotesMergeRequestRepository {
        let networkProvider = NetworkProviderFactory.create(networkService: session)

        return NotesMergeRequestRepositoryFactory.makeGithub(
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

    func test_request_note_create() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.create(
            mergeRequestIID: pullNumber,
            requestBody: .create(body: "Me too")
        )

        // then
        XCTAssertEqual(result.id, commentID)
        XCTAssertEqual(result.body, "Me too")
        XCTAssertEqual(result.author.username, "amine2233")
        XCTAssertEqual(result.noteableType, "MergeRequest")
    }

    func test_request_note_list() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.list(
            mergeRequestIID: pullNumber,
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 3)
        XCTAssertEqual(result.data.last?.id, commentID)
    }

    func test_request_note_get() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.get(
            mergeRequestIID: pullNumber,
            objectID: commentID
        )

        // then
        XCTAssertEqual(result.id, commentID)
        XCTAssertEqual(result.body, "Me too")
    }

    func test_request_note_update() async throws {
        // given
        let repository = sut()

        // when
        let result = try await repository.update(
            mergeRequestIID: pullNumber,
            objectID: commentID,
            requestBody: .update(body: "update me too")
        )

        // then
        XCTAssertEqual(result.id, commentID)
        XCTAssertEqual(result.body, "update me too")
    }

    func test_request_note_delete() async throws {
        // given
        let repository = sut()

        // when / then (no throw)
        try await repository.delete(
            mergeRequestIID: pullNumber,
            objectID: commentID
        )
    }
}
