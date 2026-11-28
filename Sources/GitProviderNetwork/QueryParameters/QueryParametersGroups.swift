import Foundation

public struct QueryParametersGroups: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case skipGroups = "skip_groups"
        case allAvailable = "all_available"
        case search
        case orderBy = "order_by"
        case sort
        case visibility
        case owned
        case active
        case page
        case perPage = "per_page"
    }

    /// Skip the group IDs passed
    public let skipGroups: [Int]?
    /// When true, returns all accessible groups. When false, returns only groups where the user is a member.
    /// Defaults to false for users, true for administrators. Unauthenticated requests always return all
    /// public groups.
    /// The owned and min_access_level attributes take precedence.
    public let allAvailable: Bool?
    /// Return the list of authorized groups matching the search criteria
    public let search: String?
    /// Return projects ordered
    public let orderBy: OrderBy?
    /// Return projects sorted in asc or desc order. Default is desc.
    public let sort: Sort?
    /// Limit by visibility
    public let visibility: Visibility?
    /// Limit to groups explicitly owned by the current user
    public let owned: Bool?
    /// Limit by groups that are not archived and not marked for deletion.
    public let active: Bool?
    /// Page number (default: 1).
    public let page: Int?
    /// Number of items to list per page (default: 20, max: 100).
    public let perPage: Int?

    public init(
        skipGroups: [Int]? = nil,
        allAvailable: Bool? = nil,
        search: String? = nil,
        orderBy: OrderBy? = nil,
        sort: Sort? = nil,
        visibility: Visibility? = nil,
        owned: Bool? = nil,
        active: Bool? = nil,
        page: Int? = nil,
        perPage: Int? = nil
    ) {
        self.skipGroups = skipGroups
        self.allAvailable = allAvailable
        self.search = search
        self.orderBy = orderBy
        self.sort = sort
        self.visibility = visibility
        self.owned = owned
        self.active = active
        self.page = page
        self.perPage = perPage
    }
}
