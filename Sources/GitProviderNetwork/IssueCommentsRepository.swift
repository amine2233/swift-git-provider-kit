import GitProviderModel

/// A protocol defining the methods for the comments of the issues of one project.
public protocol IssueCommentsRepository: Sendable {
    /// Lists the comments of an issue, oldest first.
    ///
    /// - Parameters:
    ///   - issueNumber: ``GitIssue/number``.
    ///   - queryParameters: The page.
    /// - Returns: One page of comments.
    func comments(
        issueNumber: Int,
        queryParameters: QueryParametersPage
    ) async throws -> Pagination<GitIssueComment>

    /// Adds a comment to an issue.
    ///
    /// - Parameters:
    ///   - issueNumber: ``GitIssue/number``.
    ///   - body: The content, in Markdown.
    /// - Returns: The created comment.
    func create(
        issueNumber: Int,
        body: String
    ) async throws -> GitIssueComment

    /// Changes the content of a comment.
    ///
    /// - Parameters:
    ///   - issueNumber: ``GitIssue/number``.
    ///   - commentID: ``GitIssueComment/id``.
    ///   - body: The new content.
    /// - Returns: The updated comment.
    func update(
        issueNumber: Int,
        commentID: Int,
        body: String
    ) async throws -> GitIssueComment

    /// Deletes a comment.
    ///
    /// - Parameters:
    ///   - issueNumber: ``GitIssue/number``.
    ///   - commentID: ``GitIssueComment/id``.
    func delete(
        issueNumber: Int,
        commentID: Int
    ) async throws
}

/// A factory that creates instances of `IssueCommentsRepository`.
public enum IssueCommentsRepositoryFactory {}
