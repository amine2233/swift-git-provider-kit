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
}
