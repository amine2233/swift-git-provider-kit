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
    static let semverVersionNotFound = Self(rawValue: "semver_version_not_found")
    static let unauthorized = Self(rawValue: "unauthorized")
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
