import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension GitProjectsRepositoryFactory {
    /// Creates the projects repository of a GitLab instance.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `GitProjectsRepository`.
    public static func makeGitlab(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> any GitProjectsRepository {
        GitProjectsRepositoryGitlab(
            api: GitlabAPI(baseURL: baseURL, jsonDecoder: jsonDecoder, networkProvider: networkProvider)
        )
    }
}

/// https://docs.gitlab.com/api/projects/
private struct GitProjectsRepositoryGitlab: GitProjectsRepository {
    let api: GitlabAPI

    func projects(
        queryParameters: QueryParametersGitProjects
    ) async throws -> Pagination<GitProject> {
        let scope = queryParameters.scope == .owned ? "owned" : "membership"
        return try await api.page(
            ProjectDTO.self,
            "projects",
            query: [(scope, "true"), ("search", queryParameters.search)] + order(queryParameters)
        ).map(\.model)
    }

    func projects(
        forUser username: String,
        queryParameters: QueryParametersGitProjects
    ) async throws -> Pagination<GitProject> {
        try await api.page(
            ProjectDTO.self,
            "users/\(GitlabAPI.escape(username))/projects",
            query: order(queryParameters)
        ).map(\.model)
    }

    func project(fullPath: String) async throws -> GitProject {
        try await api.decode(ProjectDTO.self, .get, "projects/\(GitlabAPI.escape(fullPath))").model
    }

    private func order(_ queryParameters: QueryParametersGitProjects) -> [(String, String?)] {
        let orderBy: OrderBy = switch queryParameters.sort {
        case .name: .name
        case .created: .createdAt
        case .updated: .lastActivityAt
        }
        return [
            ("order_by", orderBy.rawValue),
            ("sort", queryParameters.direction.rawValue),
            ("page", queryParameters.page.map(String.init)),
            ("per_page", queryParameters.perPage.map(String.init))
        ]
    }
}

private struct NamespaceDTO: Decodable, Sendable {
    let fullPath: String

    enum CodingKeys: String, CodingKey {
        case fullPath = "full_path"
    }
}

private struct ProjectDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let path: String
    let pathWithNamespace: String
    let namespace: NamespaceDTO
    let description: String?
    let defaultBranch: String?
    let webURL: String
    let visibility: GitProjectVisibility?
    let archived: Bool?
    let openIssuesCount: Int?
    let createdAt: String?
    let lastActivityAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case path
        case pathWithNamespace = "path_with_namespace"
        case namespace
        case description
        case defaultBranch = "default_branch"
        case webURL = "web_url"
        case visibility
        case archived
        case openIssuesCount = "open_issues_count"
        case createdAt = "created_at"
        case lastActivityAt = "last_activity_at"
    }

    var model: GitProject {
        GitProject(
            id: id,
            name: name,
            path: path,
            namespace: namespace.fullPath,
            fullPath: pathWithNamespace,
            description: description,
            defaultBranch: defaultBranch,
            webURL: webURL,
            // Absent only from the reduced payload sent without authentication, which lists public
            // projects.
            visibility: visibility ?? .public,
            isArchived: archived ?? false,
            openIssuesCount: openIssuesCount,
            createdAt: createdAt,
            updatedAt: lastActivityAt
        )
    }
}
