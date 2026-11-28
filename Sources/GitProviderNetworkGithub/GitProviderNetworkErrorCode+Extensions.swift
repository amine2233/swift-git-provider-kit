import GitProviderNetwork

extension GitProviderNetworkErrorCode {
    static let requestBodyNotFound = GitProviderNetworkErrorCode(rawValue: "request_body_not_found")
    static let notFound = GitProviderNetworkErrorCode(rawValue: "not_found")
    static let validationError = GitProviderNetworkErrorCode(rawValue: "validation_error")
    static let undocumented = GitProviderNetworkErrorCode(rawValue: "undocumented")
    static let unauthorized = GitProviderNetworkErrorCode(rawValue: "unauthorized")
    static let notIntegerValue = GitProviderNetworkErrorCode(rawValue: "not_integer_value")
}
