import Foundation

/// The state of a milestone.
public enum GitMilestoneState: String, Decodable, Sendable {
    /// The milestone is in progress (`active` on GitLab).
    case open
    /// The milestone is closed.
    case closed
}

/// A milestone of a project.
public struct GitMilestone: Decodable, Sendable, Hashable {
    /// The identifier to pass to repositories and issue requests: the global id on GitLab, the number on
    /// GitHub.
    public let id: Int
    /// The number shown to users: the IID on GitLab, the number on GitHub.
    public let number: Int
    /// The title. Issues are filtered by it.
    public let title: String
    /// The description.
    public let description: String?
    /// Whether the milestone is open or closed.
    public let state: GitMilestoneState
    /// The due date, as `yyyy-MM-dd`.
    public let dueDate: String?
    /// The start date, as `yyyy-MM-dd`. GitLab only.
    public let startDate: String?
    /// The URL of the milestone page.
    public let webURL: String?

    /// Creates a milestone.
    public init(
        id: Int,
        number: Int,
        title: String,
        description: String?,
        state: GitMilestoneState,
        dueDate: String?,
        startDate: String?,
        webURL: String?
    ) {
        self.id = id
        self.number = number
        self.title = title
        self.description = description
        self.state = state
        self.dueDate = dueDate
        self.startDate = startDate
        self.webURL = webURL
    }
}
