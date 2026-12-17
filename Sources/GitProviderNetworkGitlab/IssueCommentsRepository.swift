import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension IssueCommentsRepositoryFactory {
    /// Creates the issue comments repository of a GitLab project.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The GitLab project id.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `IssueCommentsRepository`.
    public static func makeGitlab(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> any IssueCommentsRepository {
        IssueCommentsRepositoryGitlab(
            projectID: projectID,
            api: GitlabAPI(baseURL: baseURL, jsonDecoder: jsonDecoder, networkProvider: networkProvider)
        )
    }
}

/// https://docs.gitlab.com/api/notes/#issues
private struct IssueCommentsRepositoryGitlab: IssueCommentsRepository {
    let projectID: Int
    let api: GitlabAPI

    private func path(issueNumber: Int) -> String {
        "projects/\(projectID)/issues/\(issueNumber)/notes"
    }

    func comments(
        issueNumber: Int,
        queryParameters: QueryParametersPage
    ) async throws -> Pagination<GitIssueComment> {
        try await api.page(
            NoteDTO.self,
            path(issueNumber: issueNumber),
            query: [
                ("sort", "asc"),
                ("order_by", "created_at"),
                ("page", queryParameters.page.map(String.init)),
                ("per_page", queryParameters.perPage.map(String.init))
            ]
        ).map(\.model)
    }

    func create(issueNumber: Int, body: String) async throws -> GitIssueComment {
        try await api.decode(
            NoteDTO.self,
            .post,
            path(issueNumber: issueNumber),
            body: RequestBodyFactory.encodableBody(model: NoteBody(body: body))
        ).model
    }

    func update(issueNumber: Int, commentID: Int, body: String) async throws -> GitIssueComment {
        try await api.decode(
            NoteDTO.self,
            .put,
            "\(path(issueNumber: issueNumber))/\(commentID)",
            body: RequestBodyFactory.encodableBody(model: NoteBody(body: body))
        ).model
    }

    func delete(issueNumber: Int, commentID: Int) async throws {
        try await api.send(.delete, "\(path(issueNumber: issueNumber))/\(commentID)")
    }
}

private struct NoteBody: Encodable, Sendable {
    let body: String
}

private struct NoteDTO: Decodable, Sendable {
    let id: Int
    let body: String
    let author: GitlabUserDTO?
    let createdAt: String
    let updatedAt: String
    let system: Bool?

    enum CodingKeys: String, CodingKey {
        case id
        case body
        case author
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case system
    }

    var model: GitIssueComment {
        GitIssueComment(
            id: id,
            body: body,
            author: author?.model,
            createdAt: createdAt,
            updatedAt: updatedAt,
            isSystem: system ?? false
        )
    }
}
