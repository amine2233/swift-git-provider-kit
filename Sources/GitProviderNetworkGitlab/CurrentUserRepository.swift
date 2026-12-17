import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension CurrentUserRepositoryFactory {
    /// Creates the current user repository of a GitLab instance.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `CurrentUserRepository`.
    public static func makeGitlab(
        baseURL: String,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> any CurrentUserRepository {
        CurrentUserRepositoryGitlab(
            api: GitlabAPI(baseURL: baseURL, jsonDecoder: jsonDecoder, networkProvider: networkProvider)
        )
    }
}

/// https://docs.gitlab.com/api/users/#retrieve-the-current-user
private struct CurrentUserRepositoryGitlab: CurrentUserRepository {
    let api: GitlabAPI

    func currentUser() async throws -> GitUser {
        try await api.decode(GitlabUserDTO.self, .get, "user").model
    }
}
