import Foundation

public struct QueryParametersProjects: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case archived
        case orderBy = "order_by"
        case sort
        case visibility
        case page
        case perPage = "per_page"
    }

    /// Limit by archived status. default is false
    public let archived: Bool?
    /// Return projects ordered
    public let orderBy: OrderBy?
    /// Return projects sorted in asc or desc order. Default is desc.
    public let sort: Sort?
    /// Limit by projects starred by the current user.
    public let starred: Bool?
    /// Limit by visibility
    public let visibility: Visibility?
    /// Page number (default: 1).
    public let page: Int?
    /// Number of items to list per page (default: 20, max: 100).
    public let perPage: Int?

    public init(
        archived: Bool? = nil,
        orderBy: OrderBy? = nil,
        sort: Sort? = nil,
        starred: Bool? = nil,
        visibility: Visibility? = nil,
        page: Int? = nil,
        perPage: Int? = nil
    ) {
        self.archived = archived
        self.orderBy = orderBy
        self.sort = sort
        self.starred = starred
        self.visibility = visibility
        self.page = page
        self.perPage = perPage
    }
}
