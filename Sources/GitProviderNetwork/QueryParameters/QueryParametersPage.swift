import Foundation

/// The page of a list.
public struct QueryParametersPage: Sendable, Equatable {
    /// Page number, starting at 1.
    public let page: Int?
    /// Number of items per page, at most 100.
    public let perPage: Int?

    /// Creates the page of a list. Both default to the provider's own.
    public init(page: Int? = nil, perPage: Int? = nil) {
        self.page = page
        self.perPage = perPage
    }
}
