/// Detects the CI environment and repository hosting provider.
public protocol GitProviderDetection: Sendable {
    /// Detects the current CI environment.
    func detectCIEnvironment() -> CIEnvironment

    /// Detects the repository hosting provider.
    /// - Throws: `GitProviderNetworkError` with code `.noProviderDetected` if neither CI env vars nor git
    /// remote URL identify a provider.
    func detectRepositoryProvider() throws -> GitProvider

    /// Performs full detection (CI environment + repository provider).
    /// - Throws: `GitProviderNetworkError` with code `.noProviderDetected` if the repository provider cannot
    /// be determined.
    func detect() throws -> GitProviderDetectionResult
}
