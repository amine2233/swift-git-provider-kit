import Foundation

/// Which projects of the authenticated user to list.
public enum GitProjectScope: Sendable, Equatable {
    /// The projects the user owns or is a member of.
    case membership
    /// The projects the user owns.
    case owned
}

/// The order of a project list.
public enum GitProjectSort: Sendable, Equatable {
    /// By name.
    case name
    /// By creation date.
    case created
    /// By date of the last activity.
    case updated
}

/// The scope, search, order and page of a project list.
public struct QueryParametersGitProjects: Sendable, Equatable {
    /// Which projects to list. Default is membership.
    public let scope: GitProjectScope
    /// Text to find in the name of the project.
    public let search: String?
    /// The order. Default is the last activity.
    public let sort: GitProjectSort
    /// The direction of the order. Default is descending.
    public let direction: Sort
    /// Page number, starting at 1.
    public let page: Int?
    /// Number of items per page, at most 100.
    public let perPage: Int?

    /// Creates the parameters of a project list.
    public init(
        scope: GitProjectScope = .membership,
        search: String? = nil,
        sort: GitProjectSort = .updated,
        direction: Sort = .desc,
        page: Int? = nil,
        perPage: Int? = nil
    ) {
        self.scope = scope
        self.search = search
        self.sort = sort
        self.direction = direction
        self.page = page
        self.perPage = perPage
    }
}
