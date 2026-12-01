import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

/// A factory that creates instances of `DiffCommentsRepository`.
extension DiffCommentsRepositoryFactory {
    /// Creates and returns an instance of `DiffCommentsRepository` backed by GitHub review comments.
    ///
    /// A new comment is a review comment on the right side of the diff, at the head commit of the pull
    /// request. `mergeRequestIID` is the pull request number and `objectID` the comment id.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - owner: The account owner of the repository. The name is not case sensitive.
    ///   - repo: The name of the repository without the `.git` extension. The name is not case sensitive.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `DiffCommentsRepository`.
    public static func makeGithub(
        baseURL: String,
        owner: String,
        repo: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> DiffCommentsRepository {
        DiffCommentsRepositoryGithub(
            baseURL: baseURL,
            owner: owner,
            repo: repo,
            jsonDecoder: jsonDecoder,
            networkProvider: networkProvider
        )
    }
}

private struct DiffCommentsRepositoryGithub: DiffCommentsRepository {
    private static let pageSize = 100

    private let baseURL: String
    private let owner: String
    private let repo: String
    private let jsonDecoder: JSONDecoder
    private let networkProvider: any NetworkProvider

    init(
        baseURL: String,
        owner: String,
        repo: String,
        jsonDecoder: JSONDecoder,
        networkProvider: any NetworkProvider
    ) {
        self.baseURL = baseURL
        self.owner = owner
        self.repo = repo
        self.jsonDecoder = jsonDecoder
        self.networkProvider = networkProvider
    }

    func create(
        mergeRequestIID: Int,
        requestBody: DiffCommentRequest
    ) async throws -> DiffComment {
        let head = try await headSHA(pullNumber: mergeRequestIID)
        return try await createComment(pullNumber: mergeRequestIID, head: head, requestBody: requestBody)
    }

    /// Posts every comment in one review, so the pull request timeline gets one entry.
    func createBatch(
        mergeRequestIID: Int,
        requestBodies: [DiffCommentRequest]
    ) async throws -> [DiffComment] {
        guard !requestBodies.isEmpty else { return [] }

        let head = try await headSHA(pullNumber: mergeRequestIID)
        let review = ReviewRequest(
            commitID: head,
            event: "COMMENT",
            comments: requestBodies.map {
                ReviewRequest.Comment(path: $0.path, line: $0.line, side: "RIGHT", body: $0.body)
            }
        )
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "repos/\(owner)/\(repo)/pulls/\(mergeRequestIID)/reviews",
                method: .post,
                body: RequestBodyFactory.encodableBody(model: review)
            )
        )
        // shortcut: GitHub rejects the whole review when one line is outside the diff and does not say
        // which one, so every comment is retried alone; filter the rejected ones if GitHub starts naming
        // them.
        if response.statusCode == 422 {
            return try await createEach(pullNumber: mergeRequestIID, head: head, requestBodies: requestBodies)
        }
        let created = try response
            .requireSuccess()
            .validate()
            .decode(Review.self, using: jsonDecoder)
        return try await comments(
            path: "repos/\(owner)/\(repo)/pulls/\(mergeRequestIID)/reviews/\(created.id)/comments"
        )
    }

    func list(
        mergeRequestIID: Int
    ) async throws -> [DiffComment] {
        try await comments(path: "repos/\(owner)/\(repo)/pulls/\(mergeRequestIID)/comments")
    }

    func update(
        mergeRequestIID: Int,
        objectID: Int,
        body: String
    ) async throws -> DiffComment {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "repos/\(owner)/\(repo)/pulls/comments/\(objectID)",
                method: .patch,
                body: RequestBodyFactory.encodableBody(model: NotesMergeRequestRequest.update(body: body))
            )
        )
        return try response
            .validate()
            .decode(ReviewComment.self, using: jsonDecoder)
            .diffComment
    }

    func delete(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "repos/\(owner)/\(repo)/pulls/comments/\(objectID)",
                method: .delete
            )
        )
        try response.validate()
    }

    private func createComment(
        pullNumber: Int,
        head: String,
        requestBody: DiffCommentRequest
    ) async throws -> DiffComment {
        let comment = ReviewCommentRequest(
            body: requestBody.body,
            commitID: head,
            path: requestBody.path,
            line: requestBody.line,
            side: "RIGHT"
        )
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "repos/\(owner)/\(repo)/pulls/\(pullNumber)/comments",
                method: .post,
                body: RequestBodyFactory.encodableBody(model: comment)
            )
        )
        return try response
            .requireSuccess()
            .validate()
            .decode(ReviewComment.self, using: jsonDecoder)
            .diffComment
    }

    /// Creates the comments one by one and skips the ones GitHub rejects. Throws only when all are rejected.
    private func createEach(
        pullNumber: Int,
        head: String,
        requestBodies: [DiffCommentRequest]
    ) async throws -> [DiffComment] {
        var created: [DiffComment] = []
        var firstError: (any Error)?
        for requestBody in requestBodies {
            do {
                try await created.append(createComment(
                    pullNumber: pullNumber,
                    head: head,
                    requestBody: requestBody
                ))
            } catch {
                firstError = firstError ?? error
            }
        }
        if created.isEmpty, let firstError {
            throw firstError
        }
        return created
    }

    /// Follows the pages until one is shorter than the page size.
    private func comments(path: String) async throws -> [DiffComment] {
        var comments: [DiffComment] = []
        var page = 1
        while true {
            let response = try await networkProvider.request(
                baseURL: baseURL,
                request: RequestFactory.create(
                    path: path,
                    method: .get,
                    parameters: RequestParametersFactory.queryEncodableParameters(
                        PageParameters(perPage: Self.pageSize, page: page)
                    )
                )
            )
            let reviewComments = try response
                .requireSuccess()
                .validate()
                .decode([ReviewComment].self, using: jsonDecoder)
            comments += reviewComments.map(\.diffComment)
            guard reviewComments.count == Self.pageSize else { return comments }

            page += 1
        }
    }

    private func headSHA(pullNumber: Int) async throws -> String {
        let response = try await networkProvider.request(
            baseURL: baseURL,
            request: RequestFactory.create(
                path: "repos/\(owner)/\(repo)/pulls/\(pullNumber)",
                method: .get
            )
        )
        return try response
            .validate()
            .decode(PullRequestHead.self, using: jsonDecoder)
            .head.sha
    }
}

private struct PageParameters: Encodable, Sendable {
    let perPage: Int
    let page: Int

    enum CodingKeys: String, CodingKey {
        case perPage = "per_page"
        case page
    }
}

extension Response {
    /// The network layer does not turn an HTTP error status into an error.
    fileprivate func requireSuccess() throws -> Self {
        guard (200 ..< 300).contains(statusCode) else {
            throw GitProviderNetworkError(
                code: .undocumented,
                message: "undocumented response: \(statusCode)"
            )
        }

        return self
    }
}

private struct ReviewRequest: Encodable, Sendable {
    struct Comment: Encodable, Sendable {
        let path: String
        let line: Int
        let side: String
        let body: String
    }

    let commitID: String
    let event: String
    let comments: [Comment]

    enum CodingKeys: String, CodingKey {
        case commitID = "commit_id"
        case event
        case comments
    }
}

private struct Review: Decodable, Sendable {
    let id: Int
}

private struct ReviewCommentRequest: Encodable, Sendable {
    let body: String
    let commitID: String
    let path: String
    let line: Int
    let side: String

    enum CodingKeys: String, CodingKey {
        case body
        case commitID = "commit_id"
        case path
        case line
        case side
    }
}

private struct PullRequestHead: Decodable, Sendable {
    struct Head: Decodable, Sendable {
        let sha: String
    }

    let head: Head
}

private struct ReviewComment: Decodable, Sendable {
    let id: Int
    let body: String
    let path: String
    let line: Int?
    let originalLine: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case body
        case path
        case line
        case originalLine = "original_line"
    }

    /// A comment on an outdated line has no `line` anymore: it keeps the line of its original commit.
    var diffComment: DiffComment {
        DiffComment(id: id, body: body, path: path, line: line ?? originalLine ?? 0)
    }
}
