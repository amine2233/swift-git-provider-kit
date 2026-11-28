import GitProviderModel

/// A protocol defining the methods for notes in merge_request repository.
/// https://docs.gitlab.com/api/notes/#create-new-merge-request-note
public protocol NotesMergeRequestRepository: Sendable {
    /// Create a new object.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request id.
    ///   - requestBody: The body to request.
    /// - Returns: An object with `Tag` objects.
    /// - Throws: An error if the operation fails.
    func create(
        mergeRequestIID: Int,
        requestBody: NotesMergeRequestRequest?
    ) async throws -> MergeRequestNote

    /// Update the object.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request id.
    ///   - objectId: The id of object
    ///   - requestBody: The body to request.
    /// - Returns: An object with `Tag` objects.
    /// - Throws: An error if the operation fails.
    func update(
        mergeRequestIID: Int,
        objectID: Int,
        requestBody: NotesMergeRequestRequest?
    ) async throws -> MergeRequestNote

    /// Delete the object.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request id.
    ///   - objectId: The id of object
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Throws: An error if the operation fails.
    func delete(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws

    /// Fetches the list of projects.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request id.
    ///   - queryParameters: Optional query parameters to refine the project search.
    /// - Returns: An pagination object with array of `Tag` objects.
    /// - Throws: An error if the operation fails.
    func list(
        mergeRequestIID: Int,
        queryParameters: QueryParametersNotesMergeRequest?
    ) async throws -> Pagination<MergeRequestNote>

    /// Fetch the object.
    ///
    /// - Parameters:
    ///   - mergeRequestIID: The merge request id.
    ///   - objectId: The id of object
    /// - Returns: An object with `Tag` objects.
    /// - Throws: An error if the operation fails.
    func get(
        mergeRequestIID: Int,
        objectID: Int
    ) async throws -> MergeRequestNote
}

/// Factory for creating ``NotesMergeRequestRepository`` instances.
public enum NotesMergeRequestRepositoryFactory {}
