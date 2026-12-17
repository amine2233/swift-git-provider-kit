import Foundation
import GitProviderModel
import GitProviderNetwork
import GitProviderNetworkGitlab
import Testing
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

private let baseURL = "https://gitlab.com/api/v4"

@Suite("GitLab issues")
struct GitlabIssuesTests {
    private let network = NetworkServiceMock()

    private var sut: any IssuesRepository {
        IssuesRepositoryFactory.makeGitlab(
            baseURL: baseURL,
            projectID: 42,
            networkProvider: network.networkProvider
        )
    }

    @Test("lists open issues, newest first, and reads the page headers")
    func list() async throws {
        network.stub("GET", "/projects/42/issues", fixture: "issue_list", headers: [
            "X-Total": "3", "X-Total-Pages": "2", "X-Page": "1", "X-Per-Page": "2", "X-Next-Page": "2",
            "X-Prev-Page": ""
        ])

        let page = try await sut.issues(queryParameters: .init(perPage: 2))

        #expect(network.requests.first?.query == [
            "state": "opened", "order_by": "created_at", "sort": "desc", "per_page": "2"
        ])
        #expect(page.data.map(\.number) == [12, 14])
        #expect(page.xTotal == 3)
        #expect(page.xNextPage == 2)
        #expect(page.xPrevPage == nil)
        let issue = try #require(page.data.first)
        #expect(issue.id == 5012)
        #expect(issue.state == .open)
        #expect(issue.body == "Steps to reproduce")
        #expect(issue.labels == ["bug", "ui"])
        #expect(issue.author?.username == "alice")
        #expect(issue.assignees.map(\.id) == [102])
        #expect(issue.milestone?.id == 9001)
        #expect(issue.milestone?.number == 1)
        #expect(issue.commentsCount == 2)
        #expect(page.data.last?.milestone == nil)
        #expect(page.data.last?.body == nil)
    }

    @Test("sends every filter, encoding reserved characters")
    func filters() async throws {
        network.stub("GET", "/projects/42/issues", fixture: "issue_list")

        _ = try await sut.issues(queryParameters: .init(
            state: .all,
            labels: ["bug", "good first issue"],
            assignee: .user("bob"),
            milestone: .milestone(id: 9001, title: "v1.0"),
            search: "C++ & crash",
            sort: .updated,
            direction: .asc,
            page: 3
        ))

        let request = try #require(network.requests.first)
        #expect(request.query == [
            "state": "all", "labels": "bug,good first issue", "assignee_username": "bob",
            "milestone": "v1.0", "search": "C++ & crash", "order_by": "updated_at", "sort": "asc", "page": "3"
        ])
        #expect(request.url?.absoluteString.contains("search=C%2B%2B%20%26%20crash") == true)
    }

    @Test("filters on the presence of an assignee and of a milestone", arguments: [
        (GitAssigneeFilter.none, GitMilestoneFilter.none, "None"),
        (.any, .any, "Any")
    ])
    func presenceFilters(
        assignee: GitAssigneeFilter,
        milestone: GitMilestoneFilter,
        value: String
    ) async throws {
        network.stub("GET", "/projects/42/issues", fixture: "issue_list")

        _ = try await sut.issues(queryParameters: .init(assignee: assignee, milestone: milestone))

        #expect(network.requests.first?.query["assignee_id"] == value)
        #expect(network.requests.first?.query["milestone"] == value)
    }

    @Test("gets one issue")
    func get() async throws {
        network.stub("GET", "/projects/42/issues/12", fixture: "issue")

        let issue = try await sut.issue(number: 12)

        #expect(issue.title == "Crash on launch")
        #expect(issue.webURL == "https://gitlab.com/acme/rocket/-/issues/12")
    }

    @Test("creates an issue")
    func create() async throws {
        network.stub("POST", "/projects/42/issues", fixture: "issue", status: 201)

        _ = try await sut.create(requestBody: .init(
            title: "Crash on launch",
            body: "Steps",
            labels: ["bug", "ui"],
            assignees: [GitUser(id: 102, username: "bob")],
            milestoneID: 9001
        ))

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body["title"] as? String == "Crash on launch")
        #expect(body["description"] as? String == "Steps")
        #expect(body["labels"] as? String == "bug,ui")
        #expect(body["assignee_ids"] as? [Int] == [102])
        #expect(body["milestone_id"] as? Int == 9001)
        #expect(body.count == 5)
    }

    @Test("updates only what changes")
    func update() async throws {
        network.stub("PUT", "/projects/42/issues/12", fixture: "issue")

        _ = try await sut.update(number: 12, requestBody: .init(title: "New title"))

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body.count == 1)
        #expect(body["title"] as? String == "New title")
    }

    @Test("empties the labels, the assignees and the milestone")
    func clear() async throws {
        network.stub("PUT", "/projects/42/issues/12", fixture: "issue")

        let changes = UpdateIssueRequest(labels: [], assignees: [], milestoneID: .clear)
        _ = try await sut.update(number: 12, requestBody: changes)

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body["labels"] as? String == "")
        #expect(body["assignee_ids"] as? [Int] == [0])
        #expect(body["milestone_id"] as? Int == 0)
    }

    @Test("closes and reopens with a state event")
    func closeAndReopen() async throws {
        network.stub("PUT", "/projects/42/issues/12", fixture: "issue_closed")

        let closed = try await sut.close(number: 12)
        try await sut.reopen(number: 12)

        #expect(closed.state == .closed)
        #expect(closed.closedAt == "2026-11-03T12:00:00.000Z")
        #expect(network.requests.compactMap { $0.jsonBody?["state_event"] as? String } == ["close", "reopen"])
    }

    @Test("deletes an issue")
    func delete() async throws {
        network.stub("DELETE", "/projects/42/issues/12", status: 204)

        try await sut.delete(number: 12)

        #expect(network.requests("DELETE", "/projects/42/issues/12").count == 1)
    }
}

@Suite("GitLab issue comments")
struct GitlabIssueCommentsTests {
    private let network = NetworkServiceMock()

    private var sut: any IssueCommentsRepository {
        IssueCommentsRepositoryFactory.makeGitlab(
            baseURL: baseURL,
            projectID: 42,
            networkProvider: network.networkProvider
        )
    }

    @Test("lists the notes oldest first and flags the system ones")
    func list() async throws {
        network.stub("GET", "/issues/12/notes", fixture: "issue_comment_list", headers: ["X-Next-Page": "2"])

        let page = try await sut.comments(issueNumber: 12, queryParameters: .init(page: 1, perPage: 2))

        #expect(network.requests.first?.query == [
            "sort": "asc", "order_by": "created_at", "page": "1", "per_page": "2"
        ])
        #expect(page.data.map(\.id) == [701, 702])
        #expect(page.data.map(\.isSystem) == [false, true])
        #expect(page.data.first?.author?.username == "bob")
        #expect(page.xNextPage == 2)
    }

    @Test("creates a note")
    func create() async throws {
        network.stub("POST", "/issues/12/notes", fixture: "issue_comment", status: 201)

        let comment = try await sut.create(issueNumber: 12, body: "I can reproduce")

        #expect(comment.id == 701)
        #expect(network.requests.first?.jsonBody?["body"] as? String == "I can reproduce")
    }

    @Test("updates and deletes a note")
    func updateAndDelete() async throws {
        network.stub("PUT", "/issues/12/notes/701", fixture: "issue_comment")
        network.stub("DELETE", "/issues/12/notes/701", status: 204)

        _ = try await sut.update(issueNumber: 12, commentID: 701, body: "Edited")
        try await sut.delete(issueNumber: 12, commentID: 701)

        #expect(network.requests.map(\.httpMethod) == ["PUT", "DELETE"])
        #expect(network.requests.first?.jsonBody?["body"] as? String == "Edited")
    }
}

@Suite("GitLab milestones")
struct GitlabMilestonesTests {
    private let network = NetworkServiceMock()

    private var sut: any MilestonesRepository {
        MilestonesRepositoryFactory.makeGitlab(
            baseURL: baseURL,
            projectID: 42,
            networkProvider: network.networkProvider
        )
    }

    @Test("lists the milestones of a state", arguments: [
        (GitStateFilter.open, String?.some("active")), (.closed, "closed"), (.all, nil)
    ])
    func list(state: GitStateFilter, value: String?) async throws {
        let headers = ["X-Next-Page": "2"]
        network.stub("GET", "/projects/42/milestones", fixture: "milestone_list", headers: headers)

        let page = try await sut.milestones(queryParameters: .init(state: state))

        #expect(network.requests.first?.query["state"] == value)
        #expect(page.data.map(\.id) == [9001, 9002])
        #expect(page.data.last?.dueDate == nil)
        #expect(page.xNextPage == 2)
    }

    @Test("gets one milestone by its global id")
    func get() async throws {
        network.stub("GET", "/projects/42/milestones/9001", fixture: "milestone")

        let milestone = try await sut.milestone(id: 9001)

        #expect(milestone.title == "v1.0")
        #expect(milestone.state == .open)
        #expect(milestone.dueDate == "2026-12-31")
    }

    @Test("creates a milestone")
    func create() async throws {
        network.stub("POST", "/projects/42/milestones", fixture: "milestone", status: 201)

        _ = try await sut.create(requestBody: .init(title: "v1.0", dueDate: "2026-12-31"))

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body.count == 2)
        #expect(body["due_date"] as? String == "2026-12-31")
    }

    @Test("removes a date with null and reopens")
    func update() async throws {
        network.stub("PUT", "/projects/42/milestones/9001", fixture: "milestone")

        _ = try await sut.update(id: 9001, requestBody: .init(dueDate: .clear, state: .open))

        let body = try #require(network.requests.first?.jsonBody)
        #expect(body.count == 2)
        #expect(body["due_date"] is NSNull)
        #expect(body["state_event"] as? String == "activate")
    }

    @Test("closes a milestone")
    func close() async throws {
        network.stub("PUT", "/projects/42/milestones/9001", fixture: "milestone_closed")

        let milestone = try await sut.close(id: 9001)

        #expect(milestone.state == .closed)
        #expect(network.requests.first?.jsonBody?["state_event"] as? String == "close")
    }
}

@Suite("GitLab members and current user")
struct GitlabPeopleTests {
    private let network = NetworkServiceMock()

    @Test("lists the members, inherited ones included")
    func members() async throws {
        network.stub("GET", "/projects/42/members/all", fixture: "member_list", headers: ["X-Next-Page": "3"])
        let sut = ProjectMembersRepositoryFactory.makeGitlab(
            baseURL: baseURL,
            projectID: 42,
            networkProvider: network.networkProvider
        )

        let page = try await sut.members(queryParameters: .init(search: "al", page: 2, perPage: 2))

        #expect(network.requests.first?.query == ["query": "al", "page": "2", "per_page": "2"])
        #expect(page.data.map(\.username) == ["alice", "bob"])
        #expect(page.xNextPage == 3)
    }

    @Test("gets the current user")
    func currentUser() async throws {
        network.stub("GET", "/api/v4/user", fixture: "current_user")
        let sut = CurrentUserRepositoryFactory.makeGitlab(
            baseURL: baseURL,
            networkProvider: network.networkProvider
        )

        let user = try await sut.currentUser()

        #expect(user.id == 101)
        #expect(user.username == "alice")
        #expect(user.name == "Alice Martin")
    }
}

@Suite("GitLab projects")
struct GitlabGitProjectsTests {
    private let network = NetworkServiceMock()

    private var sut: any GitProjectsRepository {
        GitProjectsRepositoryFactory.makeGitlab(baseURL: baseURL, networkProvider: network.networkProvider)
    }

    @Test("lists the projects of the user")
    func list() async throws {
        network.stub("GET", "/projects", fixture: "git_project_list", headers: ["X-Next-Page": "2"])

        let page = try await sut.projects(queryParameters: .init())

        #expect(network.requests.first?.query == [
            "membership": "true", "order_by": "last_activity_at", "sort": "desc"
        ])
        #expect(page.data.map(\.fullPath) == ["acme/apps/rocket", "acme/apps/launchpad"])
        #expect(page.data.map(\.visibility) == [.private, .internal])
        #expect(page.data.map(\.isArchived) == [false, true])
        #expect(page.data.last?.defaultBranch == nil)
        #expect(page.data.first?.namespace == "acme/apps")
        #expect(page.xNextPage == 2)
    }

    @Test("searches the owned projects")
    func search() async throws {
        network.stub("GET", "/projects", fixture: "git_project_list")

        _ = try await sut.projects(queryParameters: .init(
            scope: .owned, search: "rock", sort: .name, direction: .asc, page: 2, perPage: 50
        ))

        #expect(network.requests.first?.query == [
            "owned": "true", "search": "rock", "order_by": "name", "sort": "asc",
            "page": "2", "per_page": "50"
        ])
    }

    @Test("lists the projects of a user")
    func forUser() async throws {
        network.stub("GET", "/users/alice/projects", fixture: "git_project_list")

        let page = try await sut.projects(forUser: "alice", queryParameters: .init(sort: .created))

        #expect(network.requests.first?.query == ["order_by": "created_at", "sort": "desc"])
        #expect(page.data.count == 2)
    }

    @Test("gets a project by its encoded path")
    func get() async throws {
        network.stub("GET", "/projects/acme/apps/rocket", fixture: "git_project")

        let project = try await sut.project(fullPath: "acme/apps/rocket")

        #expect(network.requests.first?.url?.absoluteString == "\(baseURL)/projects/acme%2Fapps%2Frocket")
        #expect(project.id == 42)
        #expect(project.openIssuesCount == 7)
    }
}

@Suite("GitLab error mapping")
struct GitlabErrorMappingTests {
    private let network = NetworkServiceMock()

    private var sut: any IssuesRepository {
        IssuesRepositoryFactory.makeGitlab(
            baseURL: baseURL,
            projectID: 42,
            networkProvider: network.networkProvider
        )
    }

    @Test("turns an HTTP status into a typed error", arguments: [
        (401, GitProviderNetworkErrorCode.unauthorized),
        (403, .forbidden),
        (404, .notFound),
        (409, .validationError),
        (422, .validationError),
        (429, .rateLimited),
        (500, .undocumented)
    ])
    func status(status: Int, code: GitProviderNetworkErrorCode) async throws {
        network.stub("GET", "/projects/42/issues/1", fixture: "error_not_found", status: status)

        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.issue(number: 1)
        }

        #expect(error?.code == code)
        #expect(error?.message == "404 Project Not Found")
    }

    @Test("reads field errors")
    func fieldErrors() async throws {
        network.stub("POST", "/projects/42/issues", fixture: "error_validation", status: 400)

        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.create(requestBody: .init(title: ""))
        }

        #expect(error?.message == "title can't be blank")
    }

    @Test("does not report a refused deletion as a success")
    func refusedDeletion() async throws {
        network.stub("DELETE", "/projects/42/issues/12", fixture: "error_forbidden", status: 403)

        let error = await #expect(throws: GitProviderNetworkError.self) {
            try await sut.delete(number: 12)
        }

        #expect(error?.code == .forbidden)
        #expect(error?.message == "insufficient_scope, The request requires higher privileges")
    }
}

@Suite("GitLab labels pages and errors")
struct GitlabLabelsPaginationTests {
    private let network = NetworkServiceMock()

    private var sut: any LabelsRepository {
        LabelsRepositoryFactory.makeGitlab(
            baseURL: baseURL,
            projectID: 1,
            networkProvider: network.networkProvider
        )
    }

    @Test("asks for a page and reads lowercase headers")
    func list() async throws {
        network.stub("GET", "/projects/1/labels", fixture: "labels_list", headers: ["x-next-page": "3"])

        let page = try await sut.labels(queryParameters: .init(search: "bug", page: 2, perPage: 5))

        #expect(network.requests.first?.query == ["search": "bug", "page": "2", "per_page": "5"])
        #expect(page.xNextPage == 3)
    }

    @Test("encodes a label name holding a slash")
    func encodedName() async throws {
        network.stub("DELETE", "/labels/area/ui", status: 204)

        try await sut.delete(labelId: "area/ui")

        #expect(network.requests.first?.url?.absoluteString == "\(baseURL)/projects/1/labels/area%2Fui")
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
