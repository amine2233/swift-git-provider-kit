import Foundation

/// The state and page of a milestone list.
public struct QueryParametersMilestones: Sendable, Equatable {
    /// The states to keep. Default is open.
    public let state: GitStateFilter
    /// Page number, starting at 1.
    public let page: Int?
    /// Number of items per page, at most 100.
    public let perPage: Int?

    /// Creates the parameters of a milestone list.
    public init(state: GitStateFilter = .open, page: Int? = nil, perPage: Int? = nil) {
        self.state = state
        self.page = page
        self.perPage = perPage
    }
}
