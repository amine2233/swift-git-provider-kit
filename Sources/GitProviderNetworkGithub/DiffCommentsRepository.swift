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
                path: "repos/\(owner)/\(repo)/pulls/\(mergeRequestIID)/comments",
                method: .post,
                body: RequestBodyFactory.encodableBody(model: comment)
            )
        )
        return try response
            .validate()
            .decode(ReviewComment.self, using: jsonDecoder)
            .diffComment
    }

    func list(
        mergeRequestIID: Int
    ) async throws -> [DiffComment] {
        var comments: [DiffComment] = []
        var page = 1
        while true {
            let response = try await networkProvider.request(
                baseURL: baseURL,
                request: RequestFactory.create(
                    path: "repos/\(owner)/\(repo)/pulls/\(mergeRequestIID)/comments",
                    method: .get,
                    parameters: RequestParametersFactory.queryEncodableParameters(
                        PageParameters(perPage: Self.pageSize, page: page)
                    )
                )
            )
            let reviewComments = try response
                .validate()
                .decode([ReviewComment].self, using: jsonDecoder)
            comments += reviewComments.map(\.diffComment)
            guard reviewComments.count == Self.pageSize else { return comments }

            page += 1
        }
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
