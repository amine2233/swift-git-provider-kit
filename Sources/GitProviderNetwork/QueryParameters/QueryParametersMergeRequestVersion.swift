import Foundation

public struct QueryParametersMergeRequestVersion: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case unidiff
    }

    /// The field to use as order. Either `released_at` (default) or `created_at`.
    public let unidiff: Bool?

    public init(unidiff: Bool? = nil) {
        self.unidiff = unidiff
    }
}
