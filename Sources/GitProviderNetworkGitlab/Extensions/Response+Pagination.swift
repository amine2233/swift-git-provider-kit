import Foundation
import GitProviderModel
import NetworkingMiddle

extension Response {
    func pagination<T: Decodable & Sendable>(
        _ type: [T].Type,
        using decoder: JSONDecoder
    ) throws -> Pagination<T> {
        guard let body else { throw APIError.response("body is nil.") }

        let data = try decoder.decode(type, from: body)

        return Pagination<T>(
            data: data,
            xTotal: integerHeader("x-total"),
            xTotalPages: integerHeader("x-total-pages"),
            xPrevPage: integerHeader("x-prev-page"),
            xPerPage: integerHeader("x-per-page"),
            xPage: integerHeader("x-page"),
            xNextPage: integerHeader("x-next-page")
        )
    }

    /// Header names are case insensitive and their casing depends on the platform and the HTTP version.
    private func integerHeader(_ name: String) -> Int? {
        let header = headers.first { ($0.key.base as? String)?.lowercased() == name }
        return (header?.value.value as? String).flatMap { Int($0) }
    }
}
