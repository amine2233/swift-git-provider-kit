import Foundation

public struct QueryParametersTag: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case sort
        case orderBy = "order_by"
        case search
    }

    /// The field to use as order. Either `released_at` (default) or `created_at`.
    public let orderBy: String?
    /// The direction of the order. Either `desc` (default) for descending order or `asc` for ascending order.
    public let sort: String?
    /// Return a list of tags matching the search criteria. You can use `^term` and `term$` to find `tags`
    /// that begin and end with term.
    /// No other regular expressions are supported.
    public let search: String?

    public init(
        orderBy: String? = nil,
        sort: String? = nil,
        search: String? = nil
    ) {
        self.orderBy = orderBy
        self.sort = sort
        self.search = search
    }
}
