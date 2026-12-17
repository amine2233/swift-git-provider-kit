import Foundation

/// The content of a new issue.
public struct IssueRequest: Sendable, Equatable {
    /// The title.
    public let title: String
    /// The description, in Markdown.
    public let body: String?
    /// The names of the labels.
    public let labels: [String]
    /// Who to assign. GitLab reads their `id`, GitHub their `username`.
    public let assignees: [GitUser]
    /// The ``GitMilestone/id`` of the milestone.
    public let milestoneID: Int?

    /// Creates the content of a new issue.
    public init(
        title: String,
        body: String? = nil,
        labels: [String] = [],
        assignees: [GitUser] = [],
        milestoneID: Int? = nil
    ) {
        self.title = title
        self.body = body
        self.labels = labels
        self.assignees = assignees
        self.milestoneID = milestoneID
    }
}

/// The changes to an issue. A `nil` property is left as it is.
public struct UpdateIssueRequest: Sendable, Equatable {
    /// The new title.
    public let title: String?
    /// The new description; an empty string removes it.
    public let body: String?
    /// The new labels, replacing the current ones; an empty array removes them all.
    public let labels: [String]?
    /// The new assignees, replacing the current ones; an empty array removes them all.
    public let assignees: [GitUser]?
    /// The new ``GitMilestone/id``, or ``GitFieldUpdate/clear`` to leave the milestone.
    public let milestoneID: GitFieldUpdate<Int>?
    /// The new state: closes or reopens the issue.
    public let state: GitIssueState?

    /// Creates the changes to an issue.
    public init(
        title: String? = nil,
        body: String? = nil,
        labels: [String]? = nil,
        assignees: [GitUser]? = nil,
        milestoneID: GitFieldUpdate<Int>? = nil,
        state: GitIssueState? = nil
    ) {
        self.title = title
        self.body = body
        self.labels = labels
        self.assignees = assignees
        self.milestoneID = milestoneID
        self.state = state
    }
}
