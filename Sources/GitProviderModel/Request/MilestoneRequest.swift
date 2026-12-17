import Foundation

/// The content of a new milestone.
public struct MilestoneRequest: Sendable, Equatable {
    /// The title.
    public let title: String
    /// The description.
    public let description: String?
    /// The due date, as `yyyy-MM-dd`.
    public let dueDate: String?
    /// The start date, as `yyyy-MM-dd`. GitHub has no start date and ignores it.
    public let startDate: String?

    /// Creates the content of a new milestone.
    public init(
        title: String,
        description: String? = nil,
        dueDate: String? = nil,
        startDate: String? = nil
    ) {
        self.title = title
        self.description = description
        self.dueDate = dueDate
        self.startDate = startDate
    }
}

/// The changes to a milestone. A `nil` property is left as it is.
public struct UpdateMilestoneRequest: Sendable, Equatable {
    /// The new title.
    public let title: String?
    /// The new description.
    public let description: String?
    /// The new due date as `yyyy-MM-dd`, or ``GitFieldUpdate/clear`` to remove it.
    public let dueDate: GitFieldUpdate<String>?
    /// The new start date as `yyyy-MM-dd`, or ``GitFieldUpdate/clear`` to remove it. GitLab only.
    public let startDate: GitFieldUpdate<String>?
    /// The new state: closes or reopens the milestone.
    public let state: GitMilestoneState?

    /// Creates the changes to a milestone.
    public init(
        title: String? = nil,
        description: String? = nil,
        dueDate: GitFieldUpdate<String>? = nil,
        startDate: GitFieldUpdate<String>? = nil,
        state: GitMilestoneState? = nil
    ) {
        self.title = title
        self.description = description
        self.dueDate = dueDate
        self.startDate = startDate
        self.state = state
    }
}
