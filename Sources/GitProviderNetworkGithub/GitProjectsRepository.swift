import Foundation
import GitHubRestAPIRepos
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension GitProjectsRepositoryFactory {
    /// Creates the repositories browser of a GitHub instance.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `GitProjectsRepository`.
    public static func makeGithub(
        baseURL: String,
        networkProvider: any NetworkProvider
    ) -> any GitProjectsRepository {
        GitProjectsRepositoryGithub(api: GithubAPI(baseURL: baseURL, networkProvider: networkProvider))
    }
}

/// https://docs.github.com/en/rest/repos/repos
private struct GitProjectsRepositoryGithub: GitProjectsRepository {
    let api: GithubAPI

    func projects(
        queryParameters: QueryParametersGitProjects
    ) async throws -> Pagination<GitProject> {
        guard let search = queryParameters.search, !search.isEmpty else {
            let (projects, link) = try await ownProjects(
                queryParameters: queryParameters,
                page: queryParameters.page,
                perPage: queryParameters.perPage
            )
            return link.pagination(projects, page: queryParameters.page, perPage: queryParameters.perPage)
        }

        var matches: [GitProject] = []
        var page: Int? = 1
        while let current = page {
            let (projects, link) = try await ownProjects(
                queryParameters: queryParameters,
                page: current,
                perPage: GithubAPI.maximumPageSize
            )
            matches += projects.filter { $0.name.localizedCaseInsensitiveContains(search) }
            page = link.next
        }
        return .slicing(matches, page: queryParameters.page, perPage: queryParameters.perPage)
    }

    func projects(
        forUser username: String,
        queryParameters: QueryParametersGitProjects
    ) async throws -> Pagination<GitProject> {
        let sort: Operations.ReposListForUser.Input.Query.SortPayload = switch queryParameters.sort {
        case .name: .fullName
        case .created: .created
        case .updated: .updated
        }
        let query = Operations.ReposListForUser.Input.Query(
            sort: sort,
            direction: queryParameters.direction == .asc ? .asc : .desc,
            perPage: queryParameters.perPage,
            page: queryParameters.page
        )
        let (repositories, link) = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .reposListForUser(path: .init(username: username), query: query)
                .ok.body.json
        }

        return link.pagination(
            repositories.map(\.model),
            page: queryParameters.page,
            perPage: queryParameters.perPage
        )
    }

    func project(fullPath: String) async throws -> GitProject {
        let parts = fullPath.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 2, !parts[0].isEmpty, !parts[1].isEmpty else {
            throw GitProviderNetworkError(
                code: .validationError,
                message: "A GitHub repository is named owner/repo, not \(fullPath)"
            )
        }

        return try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .reposGet(path: .init(owner: parts[0], repo: parts[1]))
                .ok.body.json
        }.output.model
    }

    private func ownProjects(
        queryParameters: QueryParametersGitProjects,
        page: Int?,
        perPage: Int?
    ) async throws -> ([GitProject], GithubLink) {
        let sort: Operations.ReposListForAuthenticatedUser.Input.Query.SortPayload =
            switch queryParameters.sort {
            case .name: .fullName
            case .created: .created
            case .updated: .updated
            }
        let query = Operations.ReposListForAuthenticatedUser.Input.Query(
            affiliation: queryParameters.scope == .owned
                ? "owner"
                : "owner,collaborator,organization_member",
            sort: sort,
            direction: queryParameters.direction == .asc ? .asc : .desc,
            perPage: perPage,
            page: page
        )
        let (repositories, link) = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .reposListForAuthenticatedUser(query: query)
                .ok.body.json
        }
        return (repositories.map(\.model), link)
    }
}

/// The fields of the three repository schemas of GitHub that make a ``GitProject``.
private struct RepositoryFields {
    let id: Int64
    let name: String
    let fullName: String
    let owner: String
    let description: String?
    let defaultBranch: String?
    let htmlURL: String
    let isPrivate: Bool
    let visibility: String?
    let isArchived: Bool?
    let createdAt: Date?
    let pushedAt: Date?

    var model: GitProject {
        GitProject(
            id: Int(id),
            name: name,
            path: name,
            namespace: owner,
            fullPath: fullName,
            description: description,
            defaultBranch: defaultBranch,
            webURL: htmlURL,
            visibility: visibility.flatMap(GitProjectVisibility.init) ?? (isPrivate ? .private : .public),
            isArchived: isArchived ?? false,
            openIssuesCount: nil,
            createdAt: createdAt?.ISO8601Format(),
            updatedAt: pushedAt?.ISO8601Format()
        )
    }
}

extension Components.Schemas.Repository {
    fileprivate var model: GitProject {
        RepositoryFields(
            id: id,
            name: name,
            fullName: fullName,
            owner: owner.login,
            description: description,
            defaultBranch: defaultBranch,
            htmlURL: htmlUrl,
            isPrivate: _private,
            visibility: visibility,
            isArchived: archived,
            createdAt: createdAt,
            pushedAt: pushedAt
        ).model
    }
}

extension Components.Schemas.MinimalRepository {
    fileprivate var model: GitProject {
        RepositoryFields(
            id: id,
            name: name,
            fullName: fullName,
            owner: owner.login,
            description: description,
            defaultBranch: defaultBranch,
            htmlURL: htmlUrl,
            isPrivate: _private,
            visibility: visibility,
            isArchived: archived,
            createdAt: createdAt,
            pushedAt: pushedAt
        ).model
    }
}

extension Components.Schemas.FullRepository {
    fileprivate var model: GitProject {
        RepositoryFields(
            id: id,
            name: name,
            fullName: fullName,
            owner: owner.login,
            description: description,
            defaultBranch: defaultBranch,
            htmlURL: htmlUrl,
            isPrivate: _private,
            visibility: visibility,
            isArchived: archived,
            createdAt: createdAt,
            pushedAt: pushedAt
        ).model
    }
}
