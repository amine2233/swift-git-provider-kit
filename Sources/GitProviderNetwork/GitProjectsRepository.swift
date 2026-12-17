import GitProviderModel

/// A protocol defining how to browse the projects (GitLab) or repositories (GitHub).
public protocol GitProjectsRepository: Sendable {
    /// Lists the projects of the authenticated user.
    ///
    /// On GitHub a search filters on this side: every page is read, then `page` and `perPage` cut the
    /// matches.
    ///
    /// - Parameter queryParameters: The scope, search, order and page.
    /// - Returns: One page of projects.
    func projects(
        queryParameters: QueryParametersGitProjects
    ) async throws -> Pagination<GitProject>

    /// Lists the projects of a user that the credentials can see.
    ///
    /// - Parameters:
    ///   - username: The login of the user.
    ///   - queryParameters: The order and page. The scope and the search are ignored.
    /// - Returns: One page of projects.
    func projects(
        forUser username: String,
        queryParameters: QueryParametersGitProjects
    ) async throws -> Pagination<GitProject>

    /// Fetches one project.
    ///
    /// - Parameter fullPath: ``GitProject/fullPath``, such as `group/subgroup/project` or `owner/repo`.
    /// - Returns: The project.
    func project(
        fullPath: String
    ) async throws -> GitProject
}

/// A factory that creates instances of `GitProjectsRepository`.
public enum GitProjectsRepositoryFactory {}
