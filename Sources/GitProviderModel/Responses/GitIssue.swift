import Foundation

/// The state of an issue.
public enum GitIssueState: String, Decodable, Sendable {
    /// The issue is open (`opened` on GitLab).
    case open
    /// The issue is closed.
    case closed
}

/// An issue of a project.
public struct GitIssue: Decodable, Sendable, Hashable {
    /// The global identifier of the issue.
    public let id: Int
    /// The number of the issue in its project (IID on GitLab). Repositories take this one.
    public let number: Int
    /// The title.
    public let title: String
    /// The description, in Markdown.
    public let body: String?
    /// Whether the issue is open or closed.
    public let state: GitIssueState
    /// Who opened the issue; `nil` when the account was removed.
    public let author: GitUser?
    /// Who the issue is assigned to.
    public let assignees: [GitUser]
    /// The names of the labels.
    public let labels: [String]
    /// The milestone of the issue.
    public let milestone: GitMilestone?
    /// The number of comments.
    public let commentsCount: Int
    /// The creation date, in ISO 8601.
    public let createdAt: String
    /// The date of the last update, in ISO 8601.
    public let updatedAt: String
    /// The closing date, in ISO 8601.
    public let closedAt: String?
    /// The URL of the issue page.
    public let webURL: String

    /// Creates an issue.
    public init(
        id: Int,
        number: Int,
        title: String,
        body: String?,
        state: GitIssueState,
        author: GitUser?,
        assignees: [GitUser],
        labels: [String],
        milestone: GitMilestone?,
        commentsCount: Int,
        createdAt: String,
        updatedAt: String,
        closedAt: String?,
        webURL: String
    ) {
        self.id = id
        self.number = number
        self.title = title
        self.body = body
        self.state = state
        self.author = author
        self.assignees = assignees
        self.labels = labels
        self.milestone = milestone
        self.commentsCount = commentsCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.closedAt = closedAt
        self.webURL = webURL
    }
}

/// A comment on an issue (a note on GitLab).
public struct GitIssueComment: Decodable, Sendable, Hashable {
    /// The identifier of the comment.
    public let id: Int
    /// The content, in Markdown.
    public let body: String
    /// Who wrote the comment; `nil` when the account was removed.
    public let author: GitUser?
    /// The creation date, in ISO 8601.
    public let createdAt: String
    /// The date of the last update, in ISO 8601.
    public let updatedAt: String
    /// Whether GitLab wrote it to record an event, such as a label change. Always `false` on GitHub.
    public let isSystem: Bool

    /// Creates a comment.
    public init(
        id: Int,
        body: String,
        author: GitUser?,
        createdAt: String,
        updatedAt: String,
        isSystem: Bool = false
    ) {
        self.id = id
        self.body = body
        self.author = author
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isSystem = isSystem
    }
}
