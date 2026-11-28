import Foundation

public struct QueryParametersNotesMergeRequest: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case sort
        case orderBy = "order_by"
    }

    /// The field to use as order. Either `released_at` (default) or `created_at`.
    public let orderBy: String?
    /// The direction of the order. Either `desc` (default) for descending order or `asc` for ascending order.
    public let sort: String?

    public init(
        orderBy: String? = nil,
        sort: String? = nil
    ) {
        self.orderBy = orderBy
        self.sort = sort
    }
}
