import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension MilestonesRepositoryFactory {
    /// Creates the milestones repository of a GitLab project.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The GitLab project id.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `MilestonesRepository`.
    public static func makeGitlab(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> any MilestonesRepository {
        MilestonesRepositoryGitlab(
            projectID: projectID,
            api: GitlabAPI(baseURL: baseURL, jsonDecoder: jsonDecoder, networkProvider: networkProvider)
        )
    }
}

/// https://docs.gitlab.com/api/milestones/
private struct MilestonesRepositoryGitlab: MilestonesRepository {
    let projectID: Int
    let api: GitlabAPI

    private var path: String {
        "projects/\(projectID)/milestones"
    }

    func milestones(
        queryParameters: QueryParametersMilestones
    ) async throws -> Pagination<GitMilestone> {
        let state: String? = switch queryParameters.state {
        case .open: "active"
        case .closed: "closed"
        case .all: nil
        }
        return try await api.page(
            GitlabMilestoneDTO.self,
            path,
            query: [
                ("state", state),
                ("page", queryParameters.page.map(String.init)),
                ("per_page", queryParameters.perPage.map(String.init))
            ]
        ).map(\.model)
    }

    func milestone(id: Int) async throws -> GitMilestone {
        try await api.decode(GitlabMilestoneDTO.self, .get, "\(path)/\(id)").model
    }

    func create(requestBody: MilestoneRequest) async throws -> GitMilestone {
        let body = MilestoneBody(
            title: requestBody.title,
            description: requestBody.description,
            dueDate: requestBody.dueDate.map { .set($0) },
            startDate: requestBody.startDate.map { .set($0) },
            stateEvent: nil
        )
        return try await api.decode(
            GitlabMilestoneDTO.self,
            .post,
            path,
            body: RequestBodyFactory.encodableBody(model: body)
        ).model
    }

    func update(id: Int, requestBody: UpdateMilestoneRequest) async throws -> GitMilestone {
        let body = MilestoneBody(
            title: requestBody.title,
            description: requestBody.description,
            dueDate: requestBody.dueDate,
            startDate: requestBody.startDate,
            stateEvent: requestBody.state.map { $0 == .closed ? "close" : "activate" }
        )
        return try await api.decode(
            GitlabMilestoneDTO.self,
            .put,
            "\(path)/\(id)",
            body: RequestBodyFactory.encodableBody(model: body)
        ).model
    }
}

private struct MilestoneBody: Encodable, Sendable {
    let title: String?
    let description: String?
    let dueDate: GitFieldUpdate<String>?
    let startDate: GitFieldUpdate<String>?
    let stateEvent: String?

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case dueDate = "due_date"
        case startDate = "start_date"
        case stateEvent = "state_event"
    }
}
