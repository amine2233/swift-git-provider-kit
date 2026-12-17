import Foundation
import GitHubRestAPIIssues
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension IssueCommentsRepositoryFactory {
    /// Creates the issue comments repository of a GitHub repository.
    ///
    /// GitHub identifies a comment within the repository, so updates and deletions ignore the issue
    /// number.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - owner: The account owner of the repository. The name is not case sensitive.
    ///   - repo: The name of the repository without the `.git` extension. The name is not case sensitive.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `IssueCommentsRepository`.
    public static func makeGithub(
        baseURL: String,
        owner: String,
        repo: String,
        networkProvider: any NetworkProvider
    ) -> any IssueCommentsRepository {
        IssueCommentsRepositoryGithub(
            owner: owner,
            repo: repo,
            api: GithubAPI(baseURL: baseURL, networkProvider: networkProvider)
        )
    }
}

/// https://docs.github.com/en/rest/issues/comments
private struct IssueCommentsRepositoryGithub: IssueCommentsRepository {
    let owner: String
    let repo: String
    let api: GithubAPI

    func comments(
        issueNumber: Int,
        queryParameters: QueryParametersPage
    ) async throws -> Pagination<GitIssueComment> {
        let (comments, link) = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesListComments(
                    path: .init(owner: owner, repo: repo, issueNumber: issueNumber),
                    query: .init(perPage: queryParameters.perPage, page: queryParameters.page)
                )
                .ok.body.json
        }

        return link.pagination(
            comments.map(\.model),
            page: queryParameters.page,
            perPage: queryParameters.perPage
        )
    }

    func create(issueNumber: Int, body: String) async throws -> GitIssueComment {
        try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesCreateComment(
                    path: .init(owner: owner, repo: repo, issueNumber: issueNumber),
                    body: .json(.init(body: body))
                )
                .created.body.json
        }.output.model
    }

    func update(issueNumber _: Int, commentID: Int, body: String) async throws -> GitIssueComment {
        try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesUpdateComment(
                    path: .init(owner: owner, repo: repo, commentId: Int64(commentID)),
                    body: .json(.init(body: body))
                )
                .ok.body.json
        }.output.model
    }

    func delete(issueNumber _: Int, commentID: Int) async throws {
        _ = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesDeleteComment(path: .init(owner: owner, repo: repo, commentId: Int64(commentID)))
                .noContent
        }
    }
}

extension Components.Schemas.IssueComment {
    fileprivate var model: GitIssueComment {
        GitIssueComment(
            id: Int(id),
            body: body ?? "",
            author: user.map {
                GitUser(
                    id: Int($0.id),
                    username: $0.login,
                    name: $0.name,
                    avatarURL: $0.avatarUrl,
                    webURL: $0.htmlUrl
                )
            },
            createdAt: createdAt.ISO8601Format(),
            updatedAt: updatedAt.ISO8601Format()
        )
    }
}
