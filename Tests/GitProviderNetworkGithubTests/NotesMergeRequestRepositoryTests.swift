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

    // MARK: - Paging and sorting

    private func sut(networkService: NetworkServiceMock) -> NotesMergeRequestRepository {
        NotesMergeRequestRepositoryFactory.makeGithub(
            baseURL: "https://api.github.com",
            owner: "amine2233",
            repo: "StateMachine",
            networkProvider: NetworkProviderFactory.create(networkService: networkService)
        )
    }

    private static func issueComment(id: Int, createdAt: String = "2026-03-27T21:19:35Z") -> [String: Any] {
        [
            "url": "https://api.github.com/repos/amine2233/StateMachine/issues/comments/\(id)",
            "html_url": "https://github.com/amine2233/StateMachine/pull/13#issuecomment-\(id)",
            "issue_url": "https://api.github.com/repos/amine2233/StateMachine/issues/13",
            "id": id,
            "node_id": "IC_\(id)",
            "user": NSNull(),
            "created_at": createdAt,
            "updated_at": createdAt,
            "body": "comment \(id)",
            "author_association": "OWNER"
        ]
    }

    func test_request_note_list_follows_every_page() async throws {
        // given
        let networkService = NetworkServiceMock()
        for (page, count) in [(1, 100), (2, 100), (3, 5)] {
            networkService.on("GET", "/issues/13/comments", query: [
                "page": "\(page)",
                "per_page": "100"
            ]) { _ in
                .init(json: (0 ..< count).map { Self.issueComment(id: page * 1_000 + $0) })
            }
        }

        // when
        let result = try await sut(networkService: networkService).list(
            mergeRequestIID: pullNumber,
            queryParameters: nil
        )

        // then
        XCTAssertEqual(result.data.count, 205)
        XCTAssertEqual(result.xTotal, 205)
        XCTAssertEqual(result.xTotalPages, 1)
        XCTAssertNil(result.xNextPage)
        XCTAssertEqual(networkService.requests.count, 3)
    }

    func test_request_note_list_sorts_by_creation_date() async throws {
        // given
        let networkService = NetworkServiceMock()
        networkService.on("GET", "/issues/13/comments") { _ in
            .init(json: [
                Self.issueComment(id: 2, createdAt: "2026-03-02T10:00:00Z"),
                Self.issueComment(id: 3, createdAt: "2026-03-03T10:00:00Z"),
                Self.issueComment(id: 1, createdAt: "2026-03-01T10:00:00Z")
            ])
        }
        let repository = sut(networkService: networkService)

        // when
        let oldestFirst = try await repository.list(mergeRequestIID: pullNumber, queryParameters: nil)
        let newestFirst = try await repository.list(
            mergeRequestIID: pullNumber,
            queryParameters: QueryParametersNotesMergeRequest(orderBy: "created_at", sort: "desc")
        )

        // then
        XCTAssertEqual(oldestFirst.data.map(\.id), [1, 2, 3])
        XCTAssertEqual(newestFirst.data.map(\.id), [3, 2, 1])
    }
}
