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
    public static func unauthorized(message: String?) -> Self {
        .init(code: .unauthorized, message: message ?? "")
    }

    public static func invalidToken(error: String, errorDescription: String?) -> Self {
        .init(
            code: .invalidToken,
            message: "error: \(error), error_description: \(errorDescription?.isEmpty == true ? "-" : errorDescription ?? "")"
        )
    }

    public static let decodeErrorResponse = Self(code: .decodeErrorResponse, message: "Decode error response")
}
