import Foundation

public struct GitProviderNetworkErrorCode: RawRepresentable, Hashable, Sendable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct GitProviderNetworkError: Error, CustomStringConvertible, Sendable, Hashable {
    public let code: GitProviderNetworkErrorCode
    public let message: String

    public var description: String {
        "\(code.rawValue): \(message)"
    }

    public init(code: GitProviderNetworkErrorCode, message: String) {
        self.code = code
        self.message = message
    }
}

extension GitProviderNetworkErrorCode {
    /// The credentials are missing or rejected (HTTP 401).
    public static let unauthorized = Self(rawValue: "unauthorized")
    /// The credentials do not allow the operation (HTTP 403).
    public static let forbidden = Self(rawValue: "forbidden")
    /// The resource does not exist, is disabled or is hidden from the credentials (HTTP 404 and 410).
    public static let notFound = Self(rawValue: "not_found")
    /// The provider refused the content of the request (HTTP 400, 409 and 422).
    public static let validationError = Self(rawValue: "validation_error")
    /// Too many requests (HTTP 429, or a GitHub 403 for an exhausted rate limit).
    public static let rateLimited = Self(rawValue: "rate_limited")
    /// The provider has no API for the operation.
    public static let unsupported = Self(rawValue: "unsupported")
    /// Any other unexpected HTTP status.
    public static let undocumented = Self(rawValue: "undocumented")
    static let semverVersionNotFound = Self(rawValue: "semver_version_not_found")
    static let invalidToken = Self(rawValue: "invlaid_token")
    static let decodeErrorResponse = Self(rawValue: "decodeErrorResponse")
}

extension GitProviderNetworkError {
    /// The request was rejected because the credentials are missing or not allowed.
    ///
    /// - Parameter message: The message returned by the provider, if any.
    public static func unauthorized(message: String?) -> Self {
        .init(code: .unauthorized, message: message ?? "")
    }

    /// The provider rejected the access token.
    ///
    /// - Parameters:
    ///   - error: The provider's error identifier.
    ///   - errorDescription: The provider's human-readable description; an empty one is shown as `-`.
    public static func invalidToken(error: String, errorDescription: String?) -> Self {
        let description = errorDescription?.isEmpty == true ? "-" : errorDescription ?? ""
        return .init(
            code: .invalidToken,
            message: "error: \(error), error_description: \(description)"
        )
    }

    /// The provider's error response body could not be decoded.
    public static let decodeErrorResponse = Self(code: .decodeErrorResponse, message: "Decode error response")
}

extension GitProviderNetworkError {
    /// The error of an HTTP response that is not a success.
    ///
    /// - Parameters:
    ///   - statusCode: The HTTP status.
    ///   - message: The message of the provider, if any.
    public static func httpStatus(_ statusCode: Int, message: String?) -> Self {
        let code: GitProviderNetworkErrorCode = switch statusCode {
        case 401: .unauthorized
        case 403: .forbidden
        case 404, 410: .notFound
        case 400, 409, 422: .validationError
        case 429: .rateLimited
        default: .undocumented
        }
        return .init(code: code, message: message ?? "HTTP \(statusCode)")
    }
}
