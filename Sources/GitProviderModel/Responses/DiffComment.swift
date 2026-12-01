import Foundation

/// A comment attached to a line of the diff of a merge request (GitLab) or a pull request (GitHub).
public struct DiffComment: Sendable, Equatable {
    /// The identifier of the comment, used to update or delete it.
    public let id: Int
    /// The content of the comment.
    public let body: String
    /// The path of the file, relative to the root of the repository.
    public let path: String
    /// The line of the file, in its new version.
    public let line: Int

    /// Creates a diff comment.
    public init(id: Int, body: String, path: String, line: Int) {
        self.id = id
        self.body = body
        self.path = path
        self.line = line
    }
}

/// What a new ``DiffComment`` says and where it goes.
public struct DiffCommentRequest: Sendable, Equatable {
    /// The path of the file, relative to the root of the repository.
    public let path: String
    /// The line of the file, in its new version. It must be part of the diff.
    public let line: Int
    /// The content of the comment.
    public let body: String

    /// Creates a request.
    public init(path: String, line: Int, body: String) {
        self.path = path
        self.line = line
        self.body = body
    }
}
