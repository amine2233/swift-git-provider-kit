import GitProviderModel

/// A protocol defining the methods for the issues of one project.
public protocol IssuesRepository: Sendable {
    /// Lists the issues. Pull requests and merge requests are never part of them.
    ///
    /// GitHub lists pull requests with the issues and they are removed here, so a page can hold fewer
    /// than `perPage` issues, even none, while `xNextPage` still announces more. On very large
    /// repositories GitHub also refuses deep page numbers (about 10 000 items) with a
    /// ``GitProviderNetworkErrorCode/validationError``: narrow the filters there.
    ///
    /// - Parameter queryParameters: The filters, order and page.
    /// - Returns: One page of issues.
    func issues(
        queryParameters: QueryParametersIssues
    ) async throws -> Pagination<GitIssue>

    /// Fetches one issue.
    ///
    /// - Parameter number: ``GitIssue/number``.
    /// - Returns: The issue.
    func issue(
        number: Int
    ) async throws -> GitIssue

    /// Opens an issue.
    ///
    /// - Parameter requestBody: The content of the issue.
    /// - Returns: The created issue.
    func create(
        requestBody: IssueRequest
    ) async throws -> GitIssue

    /// Changes an issue.
    ///
    /// - Parameters:
    ///   - number: ``GitIssue/number``.
    ///   - requestBody: The changes.
    /// - Returns: The updated issue.
    func update(
        number: Int,
        requestBody: UpdateIssueRequest
    ) async throws -> GitIssue

    /// Deletes an issue. GitLab only, and it needs the owner role.
    ///
    /// - Parameter number: ``GitIssue/number``.
    /// - Throws: A ``GitProviderNetworkError`` with the code
    ///   ``GitProviderNetworkErrorCode/unsupported`` on GitHub, whose REST API cannot delete issues.
    func delete(
        number: Int
    ) async throws
}

extension IssuesRepository {
    /// Closes an issue.
    ///
    /// - Parameter number: ``GitIssue/number``.
    /// - Returns: The closed issue.
    @discardableResult
    public func close(number: Int) async throws -> GitIssue {
        try await update(number: number, requestBody: UpdateIssueRequest(state: .closed))
    }

    /// Reopens a closed issue.
    ///
    /// - Parameter number: ``GitIssue/number``.
    /// - Returns: The reopened issue.
    @discardableResult
    public func reopen(number: Int) async throws -> GitIssue {
        try await update(number: number, requestBody: UpdateIssueRequest(state: .open))
    }
}

/// A factory that creates instances of `IssuesRepository`.
public enum IssuesRepositoryFactory {}
