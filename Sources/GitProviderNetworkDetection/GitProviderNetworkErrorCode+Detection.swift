import GitProviderNetwork

extension GitProviderNetworkErrorCode {
    /// No CI environment detected and no GitHub/GitLab remote configured.
    static let noProviderDetected = GitProviderNetworkErrorCode(rawValue: "no_provider_detected")
}
