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
            xTotal: headers["x-total"].map { $0.value as? String }.map { Int($0) },
            xTotalPages: headers["x-total-pages"].map { $0.value as? String }.map { Int($0) },
            xPrevPage: headers["x-prev-page"].map { $0.value as? String }.map { Int($0) },
            xPerPage: headers["x-per-page"].map { $0.value as? String }.map { Int($0) },
            xPage: headers["x-page"].map { $0.value as? String }.map { Int($0) },
            xNextPage: headers["x-next-page"].map { $0.value as? String }.map { Int($0) }
        )
    }
}
