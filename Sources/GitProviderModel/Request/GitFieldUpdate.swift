import Foundation

/// The change of an optional field in an update request. A `nil` update leaves the field as it is.
public enum GitFieldUpdate<Value: Sendable & Equatable>: Sendable, Equatable {
    /// Replaces the value of the field.
    case set(Value)
    /// Empties the field.
    case clear
}

extension GitFieldUpdate: Encodable where Value: Encodable {
    /// Encodes the new value, or `null` to empty the field.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case let .set(value):
            try container.encode(value)
        case .clear:
            try container.encodeNil()
        }
    }
}
