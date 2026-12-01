import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGithub
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class DiffCommentsRepositoryTests: XCTestCase {
    let session = URLSession.shared

    private let pullNumber = 13

    private func sut() -> DiffCommentsRepository {
        DiffCommentsRepositoryFactory.makeGithub(
            baseURL: "https://api.github.com",
            owner: "amine2233",
            repo: "StateMachine",
            networkProvider: NetworkProviderFactory.create(networkService: session)
        )
    }

    override func setUp() async throws {
        try MockingBird.setMockBundle(withPath: Bundle.module.resourcePath)
        MockingBird.register(inSession: session)
        let registered = URLProtocol.registerClass(MockingBird.self)
        XCTAssertTrue(registered)
    }

    func test_request_diff_comment_create() async throws {
        // when
        let result = try await sut().create(
            mergeRequestIID: pullNumber,
            requestBody: DiffCommentRequest(path: "Sources/A.swift", line: 3, body: "Unused variable")
        )

        // then
        XCTAssertEqual(result, DiffComment(id: 21, body: "Unused variable", path: "Sources/A.swift", line: 3))
    }

    func test_request_diff_comment_list_keeps_the_original_line_of_outdated_comments() async throws {
        // when
        let result = try await sut().list(mergeRequestIID: pullNumber)

        // then
        XCTAssertEqual(result.map(\.id), [21, 22])
        XCTAssertEqual(result.map(\.line), [3, 5])
    }

    func test_request_diff_comment_update() async throws {
        // when
        let result = try await sut().update(mergeRequestIID: pullNumber, objectID: 21, body: "Updated")

        // then
        XCTAssertEqual(result.id, 21)
        XCTAssertEqual(result.body, "Updated")
    }

    func test_request_diff_comment_delete() async throws {
        // when
        try await sut().delete(mergeRequestIID: pullNumber, objectID: 21)
    }

    // MARK: - Batch

    private let requestBodies = [
        DiffCommentRequest(path: "Sources/A.swift", line: 3, body: "Unused variable"),
        DiffCommentRequest(path: "Sources/B.swift", line: 99, body: "Outside the diff"),
        DiffCommentRequest(path: "Sources/C.swift", line: 7, body: "Force unwrap")
    ]

    private func sut(networkService: NetworkServiceMock) -> DiffCommentsRepository {
        networkService.on("GET", "/pulls/13") { _ in .init(json: ["head": ["sha": "abc123"]]) }
        return DiffCommentsRepositoryFactory.makeGithub(
            baseURL: "https://api.github.com",
            owner: "amine2233",
            repo: "StateMachine",
            networkProvider: NetworkProviderFactory.create(networkService: networkService)
        )
    }

    private static func reviewComment(id: Int, _ request: DiffCommentRequest) -> [String: Any] {
        ["id": id, "body": request.body, "path": request.path, "line": request.line]
    }

    func test_request_diff_comment_create_batch_sends_one_review() async throws {
        // given
        let networkService = NetworkServiceMock()
        let repository = sut(networkService: networkService)
        let bodies = requestBodies
        networkService.on("POST", "/pulls/13/reviews") { _ in .init(json: ["id": 7]) }
        networkService.on("GET", "/pulls/13/reviews/7/comments") { _ in
            .init(json: bodies.enumerated().map { Self.reviewComment(id: 30 + $0.offset, $0.element) })
        }

        // when
        let result = try await repository.createBatch(
            mergeRequestIID: pullNumber,
            requestBodies: requestBodies
        )

        // then
        XCTAssertEqual(result.map(\.id), [30, 31, 32])
        let reviews = networkService.requests("POST", "/pulls/13/reviews")
        XCTAssertEqual(reviews.count, 1)
        XCTAssertTrue(networkService.requests("POST", "/pulls/13/comments").isEmpty)
        let review = try XCTUnwrap(reviews.first?.jsonBody)
        XCTAssertEqual(review["commit_id"] as? String, "abc123")
        XCTAssertEqual(review["event"] as? String, "COMMENT")
        XCTAssertNil(review["body"])
        let comments = try XCTUnwrap(review["comments"] as? [[String: Any]])
        XCTAssertEqual(comments.map { $0["path"] as? String }, requestBodies.map(\.path))
        XCTAssertEqual(comments.map { $0["line"] as? Int }, requestBodies.map(\.line))
        XCTAssertEqual(comments.map { $0["side"] as? String }, ["RIGHT", "RIGHT", "RIGHT"])
    }

    func test_request_diff_comment_create_batch_posts_the_valid_comments_when_the_review_is_rejected(
    ) async throws {
        // given
        let networkService = NetworkServiceMock()
        let repository = sut(networkService: networkService)
        networkService.on("POST", "/pulls/13/reviews") { _ in
            .init(
                status: 422,
                json: ["message": "Unprocessable Entity", "errors": ["Line could not be resolved"]]
            )
        }
        networkService.on("POST", "/pulls/13/comments") { request in
            let body = request.jsonBody ?? [:]
            guard body["line"] as? Int != 99 else {
                return .init(status: 422, json: ["message": "Unprocessable Entity"])
            }

            return .init(status: 201, json: [
                "id": body["line"] as? Int ?? 0,
                "body": body["body"] as? String ?? "",
                "path": body["path"] as? String ?? "",
                "line": body["line"] as? Int ?? 0
            ])
        }

        // when
        let result = try await repository.createBatch(
            mergeRequestIID: pullNumber,
            requestBodies: requestBodies
        )

        // then
        XCTAssertEqual(result.map(\.path), ["Sources/A.swift", "Sources/C.swift"])
        XCTAssertEqual(networkService.requests("POST", "/pulls/13/comments").count, 3)
        XCTAssertEqual(networkService.requests("GET", "/pulls/13").count, 1)
    }

    func test_request_diff_comment_create_batch_without_comments_makes_no_request() async throws {
        // given
        let networkService = NetworkServiceMock()

        // when
        let result = try await sut(networkService: networkService).createBatch(
            mergeRequestIID: pullNumber,
            requestBodies: []
        )

        // then
        XCTAssertEqual(result, [])
        XCTAssertTrue(networkService.requests.isEmpty)
    }
}
