import Foundation

/// Which states a list keeps.
public enum GitStateFilter: Sendable, Equatable {
    /// Only the open items.
    case open
    /// Only the closed items.
    case closed
    /// Every item.
    case all
}

/// Which assignees an issue list keeps.
public enum GitAssigneeFilter: Sendable, Equatable {
    /// Issues without assignee.
    case none
    /// Issues with at least one assignee.
    case any
    /// Issues assigned to this login.
    case user(String)
}

/// Which milestones an issue list keeps.
public enum GitMilestoneFilter: Sendable, Equatable {
    /// Issues without milestone.
    case none
    /// Issues with a milestone.
    case any
    /// Issues of one milestone. Pass its `id` and `title`: each provider filters on one of them.
    case milestone(id: Int, title: String)
}

/// The date a list is ordered by.
public enum GitIssueSort: Sendable, Equatable {
    /// The creation date.
    case created
    /// The date of the last update.
    case updated
}

/// The filters, order and page of an issue list.
public struct QueryParametersIssues: Sendable, Equatable {
    /// The states to keep. Default is open.
    public let state: GitStateFilter
    /// Keeps the issues having all these labels.
    public let labels: [String]
    /// The assignees to keep.
    public let assignee: GitAssigneeFilter?
    /// The milestones to keep.
    public let milestone: GitMilestoneFilter?
    /// Words to find in the title or the description.
    ///
    /// GitHub serves a search from its search API, which allows 30 requests a minute, returns at most
    /// 1000 results and indexes new issues with a delay.
    public let search: String?
    /// The date to order by. Default is the creation date.
    public let sort: GitIssueSort
    /// The direction of the order. Default is newest first.
    public let direction: Sort
    /// Page number, starting at 1.
    public let page: Int?
    /// Number of items per page, at most 100.
    public let perPage: Int?

    /// Creates the filters of an issue list.
    public init(
        state: GitStateFilter = .open,
        labels: [String] = [],
        assignee: GitAssigneeFilter? = nil,
        milestone: GitMilestoneFilter? = nil,
        search: String? = nil,
        sort: GitIssueSort = .created,
        direction: Sort = .desc,
        page: Int? = nil,
        perPage: Int? = nil
    ) {
        self.state = state
        self.labels = labels
        self.assignee = assignee
        self.milestone = milestone
        self.search = search
        self.sort = sort
        self.direction = direction
        self.page = page
        self.perPage = perPage
    }
}
