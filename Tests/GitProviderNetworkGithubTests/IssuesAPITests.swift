import Foundation
import GitProviderModel
import GitProviderNetwork
import GitProviderNetworkGithub
import Testing
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

private let baseURL = "https://api.github.com"

/// The `Link` header GitHub sends from the middle of a list.
private let middlePage = [
    "Link": """
    <https://api.github.com/repositories/1/issues?labels=a%2Cb&page=3&after=Y3Vyc29y>; rel="next", \
    <https://api.github.com/repositories/1/issues?labels=a%2Cb&page=1>; rel="prev", \
    <https://api.github.com/repositories/1/issues?labels=a%2Cb&page=7>; rel="last"
    """
]

private func nextPage(_ page: Int) -> [String: String] {
    ["link": "<https://api.github.com/user/repos?per_page=100&page=\(page)>; rel=\"next\""]
}

@Suite("GitHub issues")
struct GithubIssuesTests {
    private let network = NetworkServiceMock()

    private var sut: any IssuesRepository {
        IssuesRepositoryFactory.makeGithub(
            baseURL: baseURL,
            owner: "acme",
            repo: "rocket",
            networkProvider: network.networkProvider
        )
    }

    @Test("lists open issues without the pull requests and reads the Link header")
    func list() async throws {
        network.stub("GET", "/repos/acme/rocket/issues", fixture: "issue_list", headers: middlePage)

        let page = try await sut.issues(queryParameters: .init(page: 2, perPage: 2))

        #expect(network.requests.first?.query == [
            "state": "open", "sort": "created", "direction": "desc", "page": "2", "per_page": "2"
        ])
        #expect(page.data.map(\.number) == [12])
        #expect(page.xPage == 2)
        #expect(page.xPerPage == 2)
        #expect(page.xNextPage == 3)
        #expect(page.xPrevPage == 1)
        #expect(page.xTotalPages == 7)
        let issue = try #require(page.data.first)
        #expect(issue.id == 5012)
        #expect(issue.state == .open)
        #expect(issue.body == "Steps to reproduce")
        #expect(issue.labels == ["bug", "ui"])
        #expect(issue.author?.username == "alice")
        #expect(issue.assignees.map(\.username) == ["bob"])
        #expect(issue.milestone?.id == 3)
        #expect(issue.milestone?.dueDate == "2026-12-31")
        #expect(issue.commentsCount == 2)
        #expect(issue.createdAt == "2026-11-01T10:00:00Z")
    }

    @Test("sends every filter")
    func filters() async throws {
        network.stub("GET", "/repos/acme/rocket/issues", fixture: "issue_list")

        let page = try await sut.issues(queryParameters: .init(
            state: .all,
            labels: ["bug", "good first issue"],
            assignee: .user("bob"),
            milestone: .milestone(id: 3, title: "v1.0"),
            sort: .updated,
            direction: .asc
        ))

        #expect(network.requests.first?.query == [
            "state": "all", "labels": "bug,good first issue", "assignee": "bob", "milestone": "3",
            "sort": "updated", "direction": "asc"
        ])
        #expect(page.xPage == 1)
        #expect(page.xNextPage == nil)
        #expect(page.xTotalPages == 1)
    }

    @Test("filters on the presence of an assignee and of a milestone", arguments: [
        (GitAssigneeFilter.none, GitMilestoneFilter.none, "none"),
        (.any, .any, "*")
    ])
    func presenceFilters(
        assignee: GitAssigneeFilter,
        milestone: GitMilestoneFilter,
        value: String
    ) async throws {
        network.stub("GET", "/repos/acme/rocket/issues", fixture: "issue_list")

        _ = try await sut.issues(queryParameters: .init(assignee: assignee, milestone: milestone))

        #expect(network.requests.first?.query["assignee"] == value)
        #expect(network.requests.first?.query["milestone"] == value)
    }

    @Test("searches through the search API, scoped to the repository")
    func search() async throws {
        network.stub("GET", "/search/issues", fixture: "issue_search", headers: middlePage)

        let page = try await sut.issues(queryParameters: .init(
            state: .closed,
            labels: ["good first issue"],
            assignee: .some(.none),
            milestone: .milestone(id: 3, title: "v1.0"),
            search: "crash repo:other/secret",
            page: 2,
            perPage: 20
        ))

        let query = try #require(network.requests.first?.query)
        #expect(query["q"] == """
        "crash" "repo:other/secret" repo:acme/rocket is:issue state:closed label:"good first issue" \
        no:assignee milestone:"v1.0"
        """)
        #expect(query["sort"] == "created")
        #expect(query["order"] == "desc")
        #expect(query["page"] == "2")
        #expect(query["per_page"] == "20")
        #expect(page.data.map(\.number) == [12])
        #expect(page.data.first?.labels == ["bug", "ui"])
        #expect(page.xTotal == 61)
        #expect(page.xTotalPages == 4)
        #expect(page.xNextPage == 3)
    }

    @Test("gets one issue")
    func get() async throws {
        network.stub("GET", "/repos/acme/rocket/issues/12", fixture: "issue")

        let issue = try await sut.issue(number: 12)

        #expect(issue.title == "Crash on launch")
        #expect(issue.webURL == "https://github.com/acme/rocket/issues/12")
    }

    @Test("does not return a pull request as an issue")
    func pullRequest() async throws {
        network.stub("GET", "/repos/acme/rocket/issues/13", fixture: "issue_pull_request")

        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.issue(number: 13)
        }

        #expect(error?.code == .notFound)
    }

    @Test("creates an issue")
    func create() async throws {
        network.stub("POST", "/repos/acme/rocket/issues", fixture: "issue", status: 201)

        _ = try await sut.create(requestBody: .init(
            title: "Crash on launch",
            body: "Steps",
            labels: ["bug", "ui"],
            assignees: [GitUser(id: 102, username: "bob")],
            milestoneID: 3
        ))

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body["title"] as? String == "Crash on launch")
        #expect(body["body"] as? String == "Steps")
        #expect(body["labels"] as? [String] == ["bug", "ui"])
        #expect(body["assignees"] as? [String] == ["bob"])
        #expect(body["milestone"] as? Int == 3)
    }

    @Test("updates only what changes")
    func update() async throws {
        network.stub("PATCH", "/repos/acme/rocket/issues/12", fixture: "issue")

        let issue = try await sut.update(number: 12, requestBody: .init(title: "New title"))

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body.count == 1)
        #expect(body["title"] as? String == "New title")
        #expect(issue.number == 12)
    }

    @Test("empties the labels, the assignees and the milestone")
    func clear() async throws {
        network.stub("PATCH", "/repos/acme/rocket/issues/12", fixture: "issue")

        let changes = UpdateIssueRequest(labels: [], assignees: [], milestoneID: .clear)
        _ = try await sut.update(number: 12, requestBody: changes)

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body["labels"] as? [String] == [])
        #expect(body["assignees"] as? [String] == [])
        #expect(body["milestone"] is NSNull)
    }

    @Test("closes and reopens with the state")
    func closeAndReopen() async throws {
        network.stub("PATCH", "/repos/acme/rocket/issues/12", fixture: "issue_closed")

        let closed = try await sut.close(number: 12)
        try await sut.reopen(number: 12)

        #expect(closed.state == .closed)
        #expect(closed.closedAt == "2026-11-03T12:00:00Z")
        #expect(network.requests.compactMap { $0.jsonBody?["state"] as? String } == ["closed", "open"])
    }

    @Test("cannot delete, without any request")
    func delete() async throws {
        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.delete(number: 12)
        }

        #expect(error?.code == .unsupported)
        #expect(network.requests.isEmpty)
    }
}

@Suite("GitHub issue comments")
struct GithubIssueCommentsTests {
    private let network = NetworkServiceMock()

    private var sut: any IssueCommentsRepository {
        IssueCommentsRepositoryFactory.makeGithub(
            baseURL: baseURL,
            owner: "acme",
            repo: "rocket",
            networkProvider: network.networkProvider
        )
    }

    @Test("lists one page of comments")
    func list() async throws {
        network.stub("GET", "/issues/12/comments", fixture: "issue_comment_list", headers: middlePage)

        let page = try await sut.comments(issueNumber: 12, queryParameters: .init(page: 2, perPage: 2))

        #expect(network.requests.first?.query == ["page": "2", "per_page": "2"])
        #expect(page.data.map(\.id) == [701, 702])
        #expect(page.data.first?.author?.username == "bob")
        #expect(page.data.first?.isSystem == false)
        #expect(page.xNextPage == 3)
    }

    @Test("creates a comment")
    func create() async throws {
        network.stub("POST", "/issues/12/comments", fixture: "issue_comment", status: 201)

        let comment = try await sut.create(issueNumber: 12, body: "I can reproduce")

        #expect(comment.id == 701)
        #expect(network.requests.first?.jsonBody?["body"] as? String == "I can reproduce")
    }

    @Test("updates and deletes a comment by its id")
    func updateAndDelete() async throws {
        network.stub("PATCH", "/repos/acme/rocket/issues/comments/701", fixture: "issue_comment")
        network.stub("DELETE", "/repos/acme/rocket/issues/comments/701", status: 204)

        _ = try await sut.update(issueNumber: 12, commentID: 701, body: "Edited")
        try await sut.delete(issueNumber: 12, commentID: 701)

        #expect(network.requests.map(\.httpMethod) == ["PATCH", "DELETE"])
        #expect(network.requests.first?.jsonBody?["body"] as? String == "Edited")
    }
}

@Suite("GitHub milestones")
struct GithubMilestonesTests {
    private let network = NetworkServiceMock()

    private var sut: any MilestonesRepository {
        MilestonesRepositoryFactory.makeGithub(
            baseURL: baseURL,
            owner: "acme",
            repo: "rocket",
            networkProvider: network.networkProvider
        )
    }

    @Test("lists the milestones of a state", arguments: [
        (GitStateFilter.open, "open"), (.closed, "closed"), (.all, "all")
    ])
    func list(state: GitStateFilter, value: String) async throws {
        network.stub("GET", "/repos/acme/rocket/milestones", fixture: "milestone_list", headers: middlePage)

        let page = try await sut.milestones(queryParameters: .init(state: state))

        #expect(network.requests.first?.query == ["state": value])
        #expect(page.data.map(\.id) == [3, 4])
        #expect(page.data.last?.dueDate == nil)
        #expect(page.xNextPage == 3)
    }

    @Test("gets one milestone by its number")
    func get() async throws {
        network.stub("GET", "/repos/acme/rocket/milestones/3", fixture: "milestone")

        let milestone = try await sut.milestone(id: 3)

        #expect(milestone.title == "v1.0")
        #expect(milestone.dueDate == "2026-12-31")
    }

    @Test("creates a milestone due at noon UTC")
    func create() async throws {
        network.stub("POST", "/repos/acme/rocket/milestones", fixture: "milestone", status: 201)

        _ = try await sut.create(requestBody: .init(title: "v1.0", dueDate: "2026-12-31"))

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body["title"] as? String == "v1.0")
        #expect(body["due_on"] as? String == "2026-12-31T12:00:00Z")
    }

    @Test("refuses a malformed date before any request")
    func malformedDate() async throws {
        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.create(requestBody: .init(title: "v1.0", dueDate: "31/12/2026"))
        }

        #expect(error?.code == .validationError)
        #expect(network.requests.isEmpty)
    }

    @Test("removes the due date with null")
    func update() async throws {
        network.stub("PATCH", "/repos/acme/rocket/milestones/3", fixture: "milestone")

        _ = try await sut.update(id: 3, requestBody: .init(title: "v1.1", dueDate: .clear))

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body.count == 2)
        #expect(body["due_on"] is NSNull)
    }

    @Test("closes a milestone")
    func close() async throws {
        network.stub("PATCH", "/repos/acme/rocket/milestones/3", fixture: "milestone")

        try await sut.close(id: 3)

        #expect(network.requests.first?.jsonBody?["state"] as? String == "closed")
    }
}

@Suite("GitHub assignees and current user")
struct GithubPeopleTests {
    private let network = NetworkServiceMock()

    private var members: any ProjectMembersRepository {
        ProjectMembersRepositoryFactory.makeGithub(
            baseURL: baseURL,
            owner: "acme",
            repo: "rocket",
            networkProvider: network.networkProvider
        )
    }

    @Test("lists the assignees")
    func list() async throws {
        network.stub("GET", "/repos/acme/rocket/assignees", fixture: "member_list", headers: middlePage)

        let page = try await members.members(queryParameters: .init(page: 2))

        #expect(network.requests.first?.query == ["page": "2"])
        #expect(page.data.map(\.username) == ["alice", "bob"])
        #expect(page.xNextPage == 3)
    }

    @Test("searches every page of assignees by login or name")
    func search() async throws {
        network.stub("GET", "/assignees", query: ["page": "1"], fixture: "member_list", headers: nextPage(2))
        network.stub("GET", "/assignees", query: ["page": "2"], fixture: "member_list")

        let page = try await members.members(queryParameters: .init(search: "MARTIN", page: 2, perPage: 1))

        #expect(network.requests.map(\.query) == [
            ["page": "1", "per_page": "100"], ["page": "2", "per_page": "100"]
        ])
        #expect(page.data.map(\.username) == ["alice"])
        #expect(page.xTotal == 2)
        #expect(page.xTotalPages == 2)
        #expect(page.xPrevPage == 1)
        #expect(page.xNextPage == nil)
    }

    @Test("gets the current user")
    func currentUser() async throws {
        network.stub("GET", "/user", fixture: "current_user")
        let sut = CurrentUserRepositoryFactory.makeGithub(
            baseURL: baseURL,
            networkProvider: network.networkProvider
        )

        let user = try await sut.currentUser()

        #expect(user.id == 101)
        #expect(user.username == "alice")
        #expect(user.name == "Alice Martin")
    }
}

@Suite("GitHub repositories")
struct GithubGitProjectsTests {
    private let network = NetworkServiceMock()

    private var sut: any GitProjectsRepository {
        GitProjectsRepositoryFactory.makeGithub(baseURL: baseURL, networkProvider: network.networkProvider)
    }

    @Test("lists the repositories of the user")
    func list() async throws {
        network.stub("GET", "/user/repos", fixture: "repository_list", headers: middlePage)

        let page = try await sut.projects(queryParameters: .init(page: 2, perPage: 2))

        #expect(network.requests.first?.query == [
            "affiliation": "owner,collaborator,organization_member",
            "sort": "updated", "direction": "desc", "page": "2", "per_page": "2"
        ])
        #expect(page.data.map(\.fullPath) == ["acme/rocket", "acme/launchpad"])
        #expect(page.data.map(\.visibility) == [.private, .public])
        #expect(page.data.map(\.isArchived) == [false, true])
        #expect(page.data.first?.namespace == "acme")
        #expect(page.data.first?.openIssuesCount == nil)
        #expect(page.xNextPage == 3)
    }

    @Test("searches the owned repositories by name")
    func search() async throws {
        let first = ["page": "1"]
        network.stub("GET", "/user/repos", query: first, fixture: "repository_list", headers: nextPage(2))
        network.stub("GET", "/user/repos", query: ["page": "2"], fixture: "repository_list")

        let page = try await sut.projects(queryParameters: .init(scope: .owned, search: "Rock", sort: .name))

        #expect(network.requests.count == 2)
        #expect(network.requests.first?.query["affiliation"] == "owner")
        #expect(network.requests.first?.query["sort"] == "full_name")
        #expect(page.data.map(\.name) == ["rocket", "rocket"])
        #expect(page.xTotal == 2)
        #expect(page.xNextPage == nil)
    }

    @Test("lists the repositories of a user")
    func forUser() async throws {
        network.stub("GET", "/users/acme/repos", fixture: "repository_list_for_user")

        let page = try await sut.projects(forUser: "acme", queryParameters: .init(sort: .created))

        #expect(network.requests.first?.query == ["sort": "created", "direction": "desc"])
        #expect(page.data.map(\.fullPath) == ["acme/rocket"])
    }

    @Test("gets a repository")
    func get() async throws {
        network.stub("GET", "/repos/acme/rocket", fixture: "repository")

        let project = try await sut.project(fullPath: "acme/rocket")

        #expect(project.id == 1)
        #expect(project.defaultBranch == "main")
        #expect(project.updatedAt == "2026-11-05T10:00:00Z")
    }

    @Test("refuses a path that is not owner/repo", arguments: ["rocket", "a/b/c", "acme/"])
    func badPath(path: String) async throws {
        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.project(fullPath: path)
        }

        #expect(error?.code == .validationError)
        #expect(network.requests.isEmpty)
    }
}

@Suite("GitHub error mapping")
struct GithubErrorMappingTests {
    private let network = NetworkServiceMock()

    private var sut: any IssuesRepository {
        IssuesRepositoryFactory.makeGithub(
            baseURL: baseURL,
            owner: "acme",
            repo: "rocket",
            networkProvider: network.networkProvider
        )
    }

    @Test("turns an HTTP status into a typed error", arguments: [
        (401, GitProviderNetworkErrorCode.unauthorized),
        (403, .forbidden),
        (404, .notFound),
        (410, .notFound),
        (422, .validationError),
        (429, .rateLimited),
        (502, .undocumented)
    ])
    func status(status: Int, code: GitProviderNetworkErrorCode) async throws {
        network.stub("GET", "/issues/1", fixture: "error_not_found", status: status)

        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.issue(number: 1)
        }

        #expect(error?.code == code)
        #expect(error?.message == "Not Found")
    }

    @Test("maps the status of a raw request and reads field errors")
    func fieldErrors() async throws {
        network.stub("PATCH", "/issues/1", fixture: "error_validation", status: 422)

        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.close(number: 1)
        }

        #expect(error?.code == .validationError)
        #expect(error?.message == "Validation Failed: title missing_field")
    }

    @Test("tells an exhausted rate limit from a refusal")
    func rateLimit() async throws {
        network.stub(
            "GET",
            "/issues/1",
            fixture: "error_not_found",
            status: 403,
            headers: ["x-ratelimit-remaining": "0"]
        )

        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.issue(number: 1)
        }

        #expect(error?.code == .rateLimited)
    }
}

@Suite("GitHub labels pages and errors")
struct GithubLabelsPaginationTests {
    private let network = NetworkServiceMock()

    private var sut: any LabelsRepository {
        LabelsRepositoryFactory.makeGithub(
            baseURL: baseURL,
            owner: "acme",
            repo: "rocket",
            networkProvider: network.networkProvider
        )
    }

    @Test("asks for a page and reads the Link header")
    func list() async throws {
        network.stub("GET", "/repos/acme/rocket/labels", fixture: "labels_list", headers: middlePage)

        let page = try await sut.labels(queryParameters: .init(page: 2, perPage: 9))

        #expect(network.requests.first?.query == ["page": "2", "per_page": "9"])
        #expect(page.data.count == 9)
        #expect(page.xNextPage == 3)
        #expect(page.xPrevPage == 1)
    }

    @Test("reports a missing label")
    func missing() async throws {
        network.stub("DELETE", "/labels/nope", fixture: "error_not_found", status: 404)

        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.delete(labelId: "nope")
        }

        #expect(error?.code == .notFound)
    }
}
