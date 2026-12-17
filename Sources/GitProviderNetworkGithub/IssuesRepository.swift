import Foundation
import GitHubRestAPIIssues
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension IssuesRepositoryFactory {
    /// Creates the issues repository of a GitHub repository.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - owner: The account owner of the repository. The name is not case sensitive.
    ///   - repo: The name of the repository without the `.git` extension. The name is not case sensitive.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `IssuesRepository`.
    public static func makeGithub(
        baseURL: String,
        owner: String,
        repo: String,
        networkProvider: any NetworkProvider
    ) -> any IssuesRepository {
        IssuesRepositoryGithub(
            owner: owner,
            repo: repo,
            api: GithubAPI(baseURL: baseURL, networkProvider: networkProvider)
        )
    }
}

/// https://docs.github.com/en/rest/issues/issues
private struct IssuesRepositoryGithub: IssuesRepository {
    let owner: String
    let repo: String
    let api: GithubAPI

    func issues(
        queryParameters: QueryParametersIssues
    ) async throws -> Pagination<GitIssue> {
        if let search = queryParameters.search, !search.isEmpty {
            return try await GithubIssueSearch(owner: owner, repo: repo, api: api)
                .issues(search: search, queryParameters: queryParameters)
        }

        let query = Operations.IssuesListForRepo.Input.Query(
            milestone: queryParameters.milestone?.githubValue,
            state: queryParameters.state.githubValue,
            assignee: queryParameters.assignee?.githubValue,
            labels: queryParameters.labels.isEmpty ? nil : queryParameters.labels.joined(separator: ","),
            sort: queryParameters.sort == .updated ? .updated : .created,
            direction: queryParameters.direction == .asc ? .asc : .desc,
            perPage: queryParameters.perPage,
            page: queryParameters.page
        )
        let (issues, link) = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesListForRepo(path: .init(owner: owner, repo: repo), query: query)
                .ok.body.json
        }

        return link.pagination(
            issues.filter { $0.pullRequest == nil }.map(\.model),
            page: queryParameters.page,
            perPage: queryParameters.perPage
        )
    }

    func issue(number: Int) async throws -> GitIssue {
        let issue = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesGet(path: .init(owner: owner, repo: repo, issueNumber: number))
                .ok.body.json
        }.output
        guard issue.pullRequest == nil else {
            throw GitProviderNetworkError(code: .notFound, message: "#\(number) is a pull request")
        }

        return issue.model
    }

    func create(requestBody: IssueRequest) async throws -> GitIssue {
        let body = Operations.IssuesCreate.Input.Body.JsonPayload(
            title: .case1(requestBody.title),
            body: requestBody.body,
            milestone: requestBody.milestoneID.map { .case2($0) },
            labels: requestBody.labels.isEmpty ? nil : requestBody.labels.map { .case1($0) },
            assignees: requestBody.assignees.isEmpty ? nil : requestBody.assignees.map(\.username)
        )
        return try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesCreate(path: .init(owner: owner, repo: repo), body: .json(body))
                .created.body.json
        }.output.model
    }

    func update(number: Int, requestBody: UpdateIssueRequest) async throws -> GitIssue {
        let body = UpdateIssueBody(
            title: requestBody.title,
            body: requestBody.body,
            state: requestBody.state.map { $0 == .closed ? "closed" : "open" },
            labels: requestBody.labels,
            assignees: requestBody.assignees.map { $0.map(\.username) },
            milestone: requestBody.milestoneID
        )
        return try await api.send(
            .patch,
            "repos/\(owner)/\(repo)/issues/\(number)",
            body: RequestBodyFactory.encodableBody(model: body)
        )
        .decode(Components.Schemas.Issue.self, using: GithubAPI.jsonDecoder)
        .model
    }

    func delete(number: Int) async throws {
        throw GitProviderNetworkError(
            code: .unsupported,
            message: "The GitHub REST API cannot delete issue #\(number); close it instead"
        )
    }
}

extension GitStateFilter {
    fileprivate var githubValue: Operations.IssuesListForRepo.Input.Query.StatePayload {
        switch self {
        case .open: .open
        case .closed: .closed
        case .all: .all
        }
    }
}

extension GitAssigneeFilter {
    fileprivate var githubValue: String {
        switch self {
        case .none: "none"
        case .any: "*"
        case let .user(username): username
        }
    }
}

extension GitMilestoneFilter {
    fileprivate var githubValue: String {
        switch self {
        case .none: "none"
        case .any: "*"
        case let .milestone(id, _): "\(id)"
        }
    }
}

private struct UpdateIssueBody: Encodable, Sendable {
    let title: String?
    let body: String?
    let state: String?
    let labels: [String]?
    let assignees: [String]?
    let milestone: GitFieldUpdate<Int>?
}

extension Components.Schemas.Issue {
    fileprivate var model: GitIssue {
        GitIssue(
            id: Int(id),
            number: number,
            title: title,
            body: body,
            state: state == "closed" ? .closed : .open,
            author: user?.model,
            assignees: assignees?.map(\.model) ?? [],
            labels: labels.compactMap { label in
                switch label {
                case let .case1(name): name
                case let .case2(object): object.name
                }
            },
            milestone: milestone?.model,
            commentsCount: comments,
            createdAt: createdAt.ISO8601Format(),
            updatedAt: updatedAt.ISO8601Format(),
            closedAt: closedAt?.ISO8601Format(),
            webURL: htmlUrl
        )
    }
}

extension Components.Schemas.NullableMilestone {
    fileprivate var model: GitMilestone {
        GitMilestone(
            id: number,
            number: number,
            title: title,
            description: description,
            state: state == .closed ? .closed : .open,
            dueDate: dueOn.map { String($0.ISO8601Format().prefix(10)) },
            startDate: nil,
            webURL: htmlUrl
        )
    }
}

extension Components.Schemas.NullableSimpleUser {
    fileprivate var model: GitUser {
        GitUser(id: Int(id), username: login, name: name, avatarURL: avatarUrl, webURL: htmlUrl)
    }
}

extension Components.Schemas.SimpleUser {
    fileprivate var model: GitUser {
        GitUser(id: Int(id), username: login, name: name, avatarURL: avatarUrl, webURL: htmlUrl)
    }
}
