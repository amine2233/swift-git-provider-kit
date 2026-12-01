import GitProviderModel

/// A protocol defining the methods for the comments on the lines of a merge request diff.
///
/// On GitLab they are the diff notes of a discussion, on GitHub the review comments of a pull request.
public protocol DiffCommentsRepository: Sendable {
    /// Adds a comment on a line of the diff.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request IID (GitLab) or the pull request number (GitHub).
    ///   - requestBody: The file, the line and the content. The line must be part of the diff,
    ///     otherwise the provider refuses the comment.
    /// - Returns: The created comment.
    func create(
        mergeRequestIID: Int,
        requestBody: DiffCommentRequest
    ) async throws -> DiffComment

    /// Lists every comment on the lines of the diff, whoever wrote them.
    ///
    /// - Parameter mergeRequestIID: The merge request IID (GitLab) or the pull request number (GitHub).
    /// - Returns: The comments, in the order of the provider.
    func list(
        mergeRequestIID: Int
    ) async throws -> [DiffComment]

    /// Changes the content of a comment.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request IID (GitLab) or the pull request number (GitHub).
    ///   - objectID: The identifier of the comment.
    ///   - body: The new content.
    /// - Returns: The updated comment.
    func update(
        mergeRequestIID: Int,
        objectID: Int,
        body: String
    ) async throws -> DiffComment

    /// Deletes a comment.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request IID (GitLab) or the pull request number (GitHub).
    ///   - objectID: The identifier of the comment.
    func delete(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws
}

/// A factory that creates instances of `DiffCommentsRepository`.
public enum DiffCommentsRepositoryFactory {}
