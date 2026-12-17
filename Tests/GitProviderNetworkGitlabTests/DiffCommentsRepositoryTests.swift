import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle
import NetworkingMiddleMocking
import XCTest
@testable import GitProviderNetworkGitlab
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class DiffCommentsRepositoryTests: XCTestCase {
    let session = URLSession.shared

    private func sut() -> DiffCommentsRepository {
        DiffCommentsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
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
            mergeRequestIID: 2,
            requestBody: DiffCommentRequest(path: "Sources/A.swift", line: 3, body: "Unused variable")
        )

        // then
        XCTAssertEqual(result, DiffComment(id: 11, body: "Unused variable", path: "Sources/A.swift", line: 3))
    }

    func test_request_diff_comment_list_reads_every_page_and_skips_general_notes() async throws {
        // when
        let result = try await sut().list(mergeRequestIID: 2)

        // then
        XCTAssertEqual(result.map(\.id), [11, 13])
        XCTAssertEqual(result.map(\.path), ["Sources/A.swift", "Sources/B.swift"])
        XCTAssertEqual(result.map(\.line), [3, 8])
    }

    func test_request_diff_comment_update() async throws {
        // when
        let result = try await sut().update(mergeRequestIID: 2, objectID: 11, body: "Updated")

        // then
        XCTAssertEqual(result.id, 11)
        XCTAssertEqual(result.body, "Updated")
    }

    func test_request_diff_comment_delete() async throws {
        // when
        try await sut().delete(mergeRequestIID: 2, objectID: 11)
    }

    // MARK: - Batch

    private let requestBodies = [
        DiffCommentRequest(path: "Sources/A.swift", line: 3, body: "Unused variable"),
        DiffCommentRequest(path: "Sources/C.swift", line: 7, body: "Force unwrap")
    ]

    private func sut(networkService: NetworkServiceMock) throws -> DiffCommentsRepository {
        let path = try XCTUnwrap(Bundle.module.path(forResource: "merge_requests_versions", ofType: "json"))
        let versions = try Data(contentsOf: URL(fileURLWithPath: path))
        networkService.on("GET", "/merge_requests/2/versions") { _ in .init(data: versions) }
        return DiffCommentsRepositoryFactory.make(
            baseURL: "https://gitlab.com/api/v4",
            projectID: 1,
            networkProvider: NetworkProviderFactory.create(networkService: networkService)
        )
    }

    func test_request_diff_comment_create_batch_publishes_the_drafts_at_once() async throws {
        // given
        let networkService = NetworkServiceMock()
        let repository = try sut(networkService: networkService)
        networkService
            .on("POST", "/merge_requests/2/draft_notes") { _ in .init(status: 201, json: ["id": 1]) }
        networkService.on("POST", "/merge_requests/2/draft_notes/bulk_publish") { _ in .init(status: 204) }
        networkService.on("GET", "/merge_requests/2/discussions") { _ in
            .init(json: [
                ["notes": [[
                    "id": 41,
                    "body": "Unused variable",
                    "position": ["new_path": "Sources/A.swift", "new_line": 3]
                ]]],
                ["notes": [[
                    "id": 42,
                    "body": "Force unwrap",
                    "position": ["new_path": "Sources/C.swift", "new_line": 7]
                ]]]
            ])
        }

        // when
        let result = try await repository.createBatch(mergeRequestIID: 2, requestBodies: requestBodies)

        // then
        XCTAssertEqual(result, [
            DiffComment(id: 41, body: "Unused variable", path: "Sources/A.swift", line: 3),
            DiffComment(id: 42, body: "Force unwrap", path: "Sources/C.swift", line: 7)
        ])
        let posts = networkService.requests.filter { $0.httpMethod == "POST" }
            .compactMap(\.url?.lastPathComponent)
        XCTAssertEqual(posts, ["draft_notes", "draft_notes", "bulk_publish"])
        let draft = try XCTUnwrap(networkService.requests("POST", "/draft_notes").first?.jsonBody)
        XCTAssertEqual(draft["note"] as? String, "Unused variable")
        let position = try XCTUnwrap(draft["position"] as? [String: Any])
        XCTAssertEqual(position["new_path"] as? String, "Sources/A.swift")
        XCTAssertEqual(position["new_line"] as? Int, 3)
        XCTAssertEqual(position["head_sha"] as? String, "79c1c064e8ce00f3700037d56f47b4f4405ae629")
        XCTAssertTrue(networkService.requests("POST", "/discussions").isEmpty)
    }

    func test_request_diff_comment_create_batch_without_comments_makes_no_request() async throws {
        // given
        let networkService = NetworkServiceMock()
        let repository = try sut(networkService: networkService)

        // when
        let result = try await repository.createBatch(mergeRequestIID: 2, requestBodies: [])

        // then
        XCTAssertEqual(result, [])
        XCTAssertTrue(networkService.requests.isEmpty)
    }
}
