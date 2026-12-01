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
}
