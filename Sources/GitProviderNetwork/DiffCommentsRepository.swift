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

    /// Adds several comments on lines of the diff at once.
    ///
    /// GitHub posts them as one review and GitLab publishes them as one batch of draft notes, so the
    /// merge request gets one notification instead of one per comment. An empty list makes no request.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request IID (GitLab) or the pull request number (GitHub).
    ///   - requestBodies: The comments to add.
    /// - Returns: The created comments. A comment on a line outside the diff may be missing from it.
    func createBatch(
        mergeRequestIID: Int,
        requestBodies: [DiffCommentRequest]
    ) async throws -> [DiffComment]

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

extension DiffCommentsRepository {
    /// Adds the comments one by one with ``create(mergeRequestIID:requestBody:)``.
    public func createBatch(
        mergeRequestIID: Int,
        requestBodies: [DiffCommentRequest]
    ) async throws -> [DiffComment] {
        var comments: [DiffComment] = []
        for requestBody in requestBodies {
            try await comments.append(create(mergeRequestIID: mergeRequestIID, requestBody: requestBody))
        }
        return comments
    }
}

/// A factory that creates instances of `DiffCommentsRepository`.
public enum DiffCommentsRepositoryFactory {}
