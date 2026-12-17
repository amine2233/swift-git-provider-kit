import Foundation

extension Pagination {
    /// Transforms the items and keeps the page information.
    ///
    /// - Parameter transform: The conversion of one item.
    /// - Returns: The same page with the converted items.
    public func map<Output: Decodable & Sendable>(
        _ transform: (T) throws -> Output
    ) rethrows -> Pagination<Output> {
        try Pagination<Output>(
            data: data.map(transform),
            xTotal: xTotal,
            xTotalPages: xTotalPages,
            xPrevPage: xPrevPage,
            xPerPage: xPerPage,
            xPage: xPage,
            xNextPage: xNextPage
        )
    }
}
