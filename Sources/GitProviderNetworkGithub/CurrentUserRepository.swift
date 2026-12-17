import Foundation
import GitHubRestAPIUsers
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension CurrentUserRepositoryFactory {
    /// Creates the current user repository of a GitHub instance.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `CurrentUserRepository`.
    public static func makeGithub(
        baseURL: String,
        networkProvider: any NetworkProvider
    ) -> any CurrentUserRepository {
        CurrentUserRepositoryGithub(api: GithubAPI(baseURL: baseURL, networkProvider: networkProvider))
    }
}

/// https://docs.github.com/en/rest/users/users#get-the-authenticated-user
private struct CurrentUserRepositoryGithub: CurrentUserRepository {
    let api: GithubAPI

    func currentUser() async throws -> GitUser {
        let payload = try await api.call { url, transport in
            try await Client(serverURL: url, transport: transport)
                .usersGetAuthenticated()
                .ok.body.json
        }.output

        switch payload {
        case let ._private(user):
            return GitUser(
                id: Int(user.id),
                username: user.login,
                name: user.name,
                avatarURL: user.avatarUrl,
                webURL: user.htmlUrl
            )
        case let ._public(user):
            return GitUser(
                id: Int(user.id),
                username: user.login,
                name: user.name,
                avatarURL: user.avatarUrl,
                webURL: user.htmlUrl
            )
        }
    }
}
