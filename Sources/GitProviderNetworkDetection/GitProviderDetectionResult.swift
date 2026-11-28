/// Combined result of git provider detection.
public struct GitProviderDetectionResult: Sendable, Equatable {
    /// The CI environment (or `.local` if not in CI).
    public let ciEnvironment: CIEnvironment

    /// The repository hosting provider.
    public let repositoryProvider: GitProvider

    public init(ciEnvironment: CIEnvironment, repositoryProvider: GitProvider) {
        self.ciEnvironment = ciEnvironment
        self.repositoryProvider = repositoryProvider
    }
}
