import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension ProjectMembersRepositoryFactory {
    /// Creates the members repository of a GitLab project.
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for the API.
    ///   - projectID: The GitLab project id.
    ///   - jsonDecoder: The JSON decoder to parse the API response. Defaults to `JSONDecoder()`.
    ///   - networkProvider: The network provider to handle requests.
    /// - Returns: An instance of `ProjectMembersRepository`.
    public static func makeGitlab(
        baseURL: String,
        projectID: Int,
        jsonDecoder: JSONDecoder = JSONDecoder(),
        networkProvider: any NetworkProvider
    ) -> any ProjectMembersRepository {
        ProjectMembersRepositoryGitlab(
            projectID: projectID,
            api: GitlabAPI(baseURL: baseURL, jsonDecoder: jsonDecoder, networkProvider: networkProvider)
        )
    }
}

/// https://docs.gitlab.com/api/members/
private struct ProjectMembersRepositoryGitlab: ProjectMembersRepository {
    let projectID: Int
    let api: GitlabAPI

    func members(
        queryParameters: QueryParametersMembers
    ) async throws -> Pagination<GitUser> {
        try await api.page(
            GitlabUserDTO.self,
            "projects/\(projectID)/members/all",
            query: [
                ("query", queryParameters.search),
                ("page", queryParameters.page.map(String.init)),
                ("per_page", queryParameters.perPage.map(String.init))
            ]
        ).map(\.model)
    }
}
