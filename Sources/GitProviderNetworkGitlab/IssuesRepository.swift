import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension IssuesRepositoryFactory {
    /// Creates the issues repository of a GitLab project.
    ///
    /// Assigning more than one user needs GitLab Premium.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The GitLab project id.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `IssuesRepository`.
    public static func makeGitlab(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> any IssuesRepository {
        IssuesRepositoryGitlab(
            projectID: projectID,
            api: GitlabAPI(baseURL: baseURL, jsonDecoder: jsonDecoder, networkProvider: networkProvider)
        )
    }
}

/// https://docs.gitlab.com/api/issues/
private struct IssuesRepositoryGitlab: IssuesRepository {
    let projectID: Int
    let api: GitlabAPI

    private var path: String {
        "projects/\(projectID)/issues"
    }

    func issues(
        queryParameters: QueryParametersIssues
    ) async throws -> Pagination<GitIssue> {
        var query: [(String, String?)] = [
            ("state", queryParameters.state.gitlabIssueValue),
            ("labels", queryParameters.labels.isEmpty ? nil : queryParameters.labels.joined(separator: ",")),
            ("search", queryParameters.search),
            ("order_by", queryParameters.sort == .updated ? "updated_at" : "created_at"),
            ("sort", queryParameters.direction.rawValue),
            ("page", queryParameters.page.map(String.init)),
            ("per_page", queryParameters.perPage.map(String.init))
        ]
        switch queryParameters.assignee {
        case .some(.none): query.append(("assignee_id", "None"))
        case .some(.any): query.append(("assignee_id", "Any"))
        case let .user(username): query.append(("assignee_username", username))
        case nil: break
        }
        switch queryParameters.milestone {
        case .some(.none): query.append(("milestone", "None"))
        case .some(.any): query.append(("milestone", "Any"))
        case let .milestone(_, title): query.append(("milestone", title))
        case nil: break
        }

        return try await api.page(IssueDTO.self, path, query: query).map(\.model)
    }

    func issue(number: Int) async throws -> GitIssue {
        try await api.decode(IssueDTO.self, .get, "\(path)/\(number)").model
    }

    func create(requestBody: IssueRequest) async throws -> GitIssue {
        let body = IssueBody(
            title: requestBody.title,
            description: requestBody.body,
            labels: requestBody.labels.isEmpty ? nil : requestBody.labels.joined(separator: ","),
            assigneeIDs: requestBody.assignees.isEmpty ? nil : requestBody.assignees.map(\.id),
            milestoneID: requestBody.milestoneID,
            stateEvent: nil
        )
        return try await api.decode(
            IssueDTO.self,
            .post,
            path,
            body: RequestBodyFactory.encodableBody(model: body)
        ).model
    }

    func update(number: Int, requestBody: UpdateIssueRequest) async throws -> GitIssue {
        // GitLab reads 0 as "nobody" and "no milestone".
        let milestoneID: Int? = switch requestBody.milestoneID {
        case let .set(id): id
        case .clear: 0
        case nil: nil
        }
        let body = IssueBody(
            title: requestBody.title,
            description: requestBody.body,
            labels: requestBody.labels?.joined(separator: ","),
            assigneeIDs: requestBody.assignees.map { $0.isEmpty ? [0] : $0.map(\.id) },
            milestoneID: milestoneID,
            stateEvent: requestBody.state.map { $0 == .closed ? "close" : "reopen" }
        )
        return try await api.decode(
            IssueDTO.self,
            .put,
            "\(path)/\(number)",
            body: RequestBodyFactory.encodableBody(model: body)
        ).model
    }

    func delete(number: Int) async throws {
        try await api.send(.delete, "\(path)/\(number)")
    }
}

extension GitStateFilter {
    fileprivate var gitlabIssueValue: String {
        switch self {
        case .open: "opened"
        case .closed: "closed"
        case .all: "all"
        }
    }
}

private struct IssueBody: Encodable, Sendable {
    let title: String?
    let description: String?
    let labels: String?
    let assigneeIDs: [Int]?
    let milestoneID: Int?
    let stateEvent: String?

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case labels
        case assigneeIDs = "assignee_ids"
        case milestoneID = "milestone_id"
        case stateEvent = "state_event"
    }
}

private struct IssueDTO: Decodable, Sendable {
    let id: Int
    let iid: Int
    let title: String
    let description: String?
    let state: String
    let author: GitlabUserDTO?
    let assignees: [GitlabUserDTO]?
    let labels: [String]
    let milestone: GitlabMilestoneDTO?
    let userNotesCount: Int?
    let createdAt: String
    let updatedAt: String
    let closedAt: String?
    let webURL: String

    enum CodingKeys: String, CodingKey {
        case id
        case iid
        case title
        case description
        case state
        case author
        case assignees
        case labels
        case milestone
        case userNotesCount = "user_notes_count"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case closedAt = "closed_at"
        case webURL = "web_url"
    }

    var model: GitIssue {
        GitIssue(
            id: id,
            number: iid,
            title: title,
            body: description,
            state: state == "closed" ? .closed : .open,
            author: author?.model,
            assignees: assignees?.map(\.model) ?? [],
            labels: labels,
            milestone: milestone?.model,
            commentsCount: userNotesCount ?? 0,
            createdAt: createdAt,
            updatedAt: updatedAt,
            closedAt: closedAt,
            webURL: webURL
        )
    }
}
