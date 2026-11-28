import Foundation

/// A request model representing a note on a merge request in GitLab.
public struct NotesMergeRequestRequest: Codable, Sendable {
    /// The content body of the note.
    public let body: String

    /// The date and time the note was created.
    public let createdAt: Date?

    /// Indicates whether the note is internal (only visible to project members).
    public let `internal`: Bool?

    enum CodingKeys: String, CodingKey {
        case createdAt = "created_at"
        case `internal`
        case body
    }

    /// Initializes a new instance of `NotesMergeRequestRequest`.
    ///
    /// - Parameters:
    ///   - body: The note's content.
    ///   - createdAt: Optional creation timestamp.
    ///   - internal: Indicates if the note should be internal.
    init(body: String, createdAt: Date?, internal: Bool?) {
        self.body = body
        self.createdAt = createdAt
        self.internal = `internal`
    }

    /// Creates a new note with optional creation date and internal visibility.
    ///
    /// - Parameters:
    ///   - body: The content of the note.
    ///   - createdAt: Optional creation timestamp.
    ///   - internal: Optional internal flag.
    /// - Returns: A configured `NotesMergeRequestRequest` instance.
    public static func create(
        body: String,
        createdAt: Date? = nil,
        internal: Bool? = nil
    ) -> NotesMergeRequestRequest {
        NotesMergeRequestRequest(
            body: body,
            createdAt: createdAt,
            internal: `internal`
        )
    }

    /// Creates an update request for an existing note.
    ///
    /// - Parameter body: The updated note content.
    /// - Returns: A `NotesMergeRequestRequest` instance for the update operation.
    public static func update(
        body: String
    ) -> NotesMergeRequestRequest {
        NotesMergeRequestRequest(
            body: body,
            createdAt: nil,
            internal: nil
        )
    }
}
