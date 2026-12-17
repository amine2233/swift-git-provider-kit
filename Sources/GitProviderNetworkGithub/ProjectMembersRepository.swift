import Foundation
import GitHubRestAPIIssues
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension ProjectMembersRepositoryFactory {
    /// Creates the assignable users repository of a GitHub repository.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - owner: The account owner of the repository. The name is not case sensitive.
    ///   - repo: The name of the repository without the `.git` extension. The name is not case sensitive.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `ProjectMembersRepository`.
    public static func makeGithub(
        baseURL: String,
        owner: String,
        repo: String,
        networkProvider: any NetworkProvider
    ) -> any ProjectMembersRepository {
        ProjectMembersRepositoryGithub(
            owner: owner,
            repo: repo,
            api: GithubAPI(baseURL: baseURL, networkProvider: networkProvider)
        )
    }
}

/// https://docs.github.com/en/rest/issues/assignees
private struct ProjectMembersRepositoryGithub: ProjectMembersRepository {
    let owner: String
    let repo: String
    let api: GithubAPI

    func members(
        queryParameters: QueryParametersMembers
    ) async throws -> Pagination<GitUser> {
        guard let search = queryParameters.search, !search.isEmpty else {
            let (users, link) = try await assignees(
                page: queryParameters.page,
                perPage: queryParameters.perPage
            )
            return link.pagination(users, page: queryParameters.page, perPage: queryParameters.perPage)
        }

        var matches: [GitUser] = []
        var page: Int? = 1
        while let current = page {
            let (users, link) = try await assignees(page: current, perPage: GithubAPI.maximumPageSize)
            matches += users.filter { user in
                user.username.localizedCaseInsensitiveContains(search)
                    || user.name?.localizedCaseInsensitiveContains(search) == true
            }
            page = link.next
        }
        return .slicing(matches, page: queryParameters.page, perPage: queryParameters.perPage)
    }

    private func assignees(page: Int?, perPage: Int?) async throws -> ([GitUser], GithubLink) {
        let (users, link) = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .issuesListAssignees(
                    path: .init(owner: owner, repo: repo),
                    query: .init(perPage: perPage, page: page)
                )
                .ok.body.json
        }
        return (
            users.map {
                GitUser(
                    id: Int($0.id),
                    username: $0.login,
                    name: $0.name,
                    avatarURL: $0.avatarUrl,
                    webURL: $0.htmlUrl
                )
            },
            link
        )
    }
}
