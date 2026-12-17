import Foundation
import GitHubRestAPISearch
import GitProviderModel
import GitProviderNetwork

/// Searches the issues of one repository: `GET /repos/{owner}/{repo}/issues` has no text search.
///
/// https://docs.github.com/en/rest/search/search#search-issues-and-pull-requests
struct GithubIssueSearch: Sendable {
    /// The search API never goes past this many results.
    private static let maximumResults = 1_000

    let owner: String
    let repo: String
    let api: GithubAPI

    func issues(
        search: String,
        queryParameters: QueryParametersIssues
    ) async throws -> Pagination<GitIssue> {
        let query = Operations.SearchIssuesAndPullRequests.Input.Query(
            q: qualifiers(search: search, queryParameters: queryParameters),
            sort: queryParameters.sort == .updated ? .updated : .created,
            order: queryParameters.direction == .asc ? .asc : .desc,
            perPage: queryParameters.perPage,
            page: queryParameters.page
        )
        let (result, link) = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .searchIssuesAndPullRequests(query: query)
                .ok.body.json
        }

        let size = queryParameters.perPage ?? GithubAPI.defaultPageSize
        let reachable = min(result.totalCount, Self.maximumResults)
        let page = link.pagination(
            result.items.map(\.model),
            page: queryParameters.page,
            perPage: queryParameters.perPage
        )
        return Pagination(
            data: page.data,
            xTotal: result.totalCount,
            xTotalPages: max((reachable + size - 1) / max(size, 1), 1),
            xPrevPage: page.xPrevPage,
            xPerPage: page.xPerPage,
            xPage: page.xPage,
            xNextPage: page.xNextPage
        )
    }

    /// Each word is quoted, so that what the user types cannot add a qualifier and leave the repository.
    private func qualifiers(search: String, queryParameters: QueryParametersIssues) -> String {
        var terms = search.split(whereSeparator: \.isWhitespace).map { quote(String($0)) }
        terms += ["repo:\(owner)/\(repo)", "is:issue"]
        terms += [stateQualifier(queryParameters.state)].compactMap { $0 }
        terms += queryParameters.labels.map { "label:\(quote($0))" }
        terms += [queryParameters.assignee.map(assigneeQualifier)].compactMap { $0 }
        terms += [queryParameters.milestone.map(milestoneQualifier)].compactMap { $0 }
        return terms.joined(separator: " ")
    }

    private func stateQualifier(_ state: GitStateFilter) -> String? {
        switch state {
        case .open: "state:open"
        case .closed: "state:closed"
        case .all: nil
        }
    }

    private func assigneeQualifier(_ assignee: GitAssigneeFilter) -> String {
        switch assignee {
        case .none: "no:assignee"
        case .any: "-no:assignee"
        case let .user(username): "assignee:\(username)"
        }
    }

    private func milestoneQualifier(_ milestone: GitMilestoneFilter) -> String {
        switch milestone {
        case .none: "no:milestone"
        case .any: "-no:milestone"
        case let .milestone(_, title): "milestone:\(quote(title))"
        }
    }

    private func quote(_ value: String) -> String {
        let escaped = value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        return "\"\(escaped)\""
    }
}

extension Components.Schemas.IssueSearchResultItem {
    fileprivate var model: GitIssue {
        GitIssue(
            id: Int(id),
            number: number,
            title: title,
            body: body,
            state: state == "closed" ? .closed : .open,
            author: user?.model,
            assignees: assignees?.map(\.model) ?? [],
            labels: labels.compactMap(\.name),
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
