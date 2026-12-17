import Foundation

/// The search and page of a member list.
public struct QueryParametersMembers: Sendable, Equatable {
    /// Text to find in the login or the name.
    public let search: String?
    /// Page number, starting at 1.
    public let page: Int?
    /// Number of items per page, at most 100.
    public let perPage: Int?

    /// Creates the parameters of a member list.
    public init(search: String? = nil, page: Int? = nil, perPage: Int? = nil) {
        self.search = search
        self.page = page
        self.perPage = perPage
    }
}
