import Foundation
import GitHubRestAPIIssues
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension MilestonesRepositoryFactory {
    /// Creates the milestones repository of a GitHub repository.
    ///
    /// GitHub milestones have no start date.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - owner: The account owner of the repository. The name is not case sensitive.
    ///   - repo: The name of the repository without the `.git` extension. The name is not case sensitive.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `MilestonesRepository`.
    public static func makeGithub(
        baseURL: String,
        owner: String,
        repo: String,
        networkProvider: any NetworkProvider
    ) -> any MilestonesRepository {
        MilestonesRepositoryGithub(
            owner: owner,
            repo: repo,
            api: GithubAPI(baseURL: baseURL, networkProvider: networkProvider)
        )
    }
}

/// https://docs.github.com/en/rest/issues/milestones
private struct MilestonesRepositoryGithub: MilestonesRepository {
    let owner: String
    let repo: String
    let api: GithubAPI

    func milestones(
        queryParameters: QueryParametersMilestones
    ) async throws -> Pagination<GitMilestone> {
        let state: Operations.IssuesListMilestones.Input.Query.StatePayload = switch queryParameters.state {
        case .open: .open
        case .closed: .closed
        case .all: .all
        }
        let (milestones, link) = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesListMilestones(
                    path: .init(owner: owner, repo: repo),
                    query: .init(state: state, perPage: queryParameters.perPage, page: queryParameters.page)
                )
                .ok.body.json
        }

        return link.pagination(
            milestones.map(\.model),
            page: queryParameters.page,
            perPage: queryParameters.perPage
        )
    }

    func milestone(id: Int) async throws -> GitMilestone {
        try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesGetMilestone(path: .init(owner: owner, repo: repo, milestoneNumber: id))
                .ok.body.json
        }.output.model
    }

    func create(requestBody: MilestoneRequest) async throws -> GitMilestone {
        let dueOn = try requestBody.dueDate.map { try Date(Self.timestamp($0), strategy: .iso8601) }
        return try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesCreateMilestone(
                    path: .init(owner: owner, repo: repo),
                    body: .json(.init(
                        title: requestBody.title,
                        description: requestBody.description,
                        dueOn: dueOn
                    ))
                )
                .created.body.json
        }.output.model
    }

    func update(id: Int, requestBody: UpdateMilestoneRequest) async throws -> GitMilestone {
        let dueOn: GitFieldUpdate<String>? = switch requestBody.dueDate {
        case let .set(date): try .set(Self.timestamp(date))
        case .clear: .clear
        case nil: nil
        }
        let body = UpdateMilestoneBody(
            title: requestBody.title,
            description: requestBody.description,
            dueOn: dueOn,
            state: requestBody.state.map { $0 == .closed ? "closed" : "open" }
        )
        return try await api.send(
            .patch,
            "repos/\(owner)/\(repo)/milestones/\(id)",
            body: RequestBodyFactory.encodableBody(model: body)
        )
        .decode(Components.Schemas.Milestone.self, using: GithubAPI.jsonDecoder)
        .model
    }

    /// GitHub takes a timestamp and keeps its day in Pacific time: noon UTC stays on the same day.
    private static func timestamp(_ day: String) throws -> String {
        let timestamp = "\(day)T12:00:00Z"
        guard day.count == 10, (try? Date(timestamp, strategy: .iso8601)) != nil else {
            throw GitProviderNetworkError(
                code: .validationError,
                message: "The date \(day) is not yyyy-MM-dd"
            )
        }

        return timestamp
    }
}

private struct UpdateMilestoneBody: Encodable, Sendable {
    let title: String?
    let description: String?
    let dueOn: GitFieldUpdate<String>?
    let state: String?

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case dueOn = "due_on"
        case state
    }
}

extension Components.Schemas.Milestone {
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
