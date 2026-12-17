import GitProviderModel

/// A protocol defining the methods for the people of one project.
public protocol ProjectMembersRepository: Sendable {
    /// Lists the users that issues can be assigned to: the members, inherited ones included, on GitLab
    /// and the assignees on GitHub.
    ///
    /// On GitHub a search filters on this side: every page is read, then `page` and `perPage` cut the
    /// matches.
    ///
    /// - Parameter queryParameters: The search and page.
    /// - Returns: One page of users.
    func members(
        queryParameters: QueryParametersMembers
    ) async throws -> Pagination<GitUser>
}

/// A factory that creates instances of `ProjectMembersRepository`.
public enum ProjectMembersRepositoryFactory {}
