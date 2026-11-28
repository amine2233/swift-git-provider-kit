import GitProviderNetwork

/// Factory for creating ``GitProviderDetection`` instances.
public enum GitProviderDetectionFactory {
    /// Creates a ``GitProviderDetection`` instance with the given providers.
    ///
    /// - Parameters:
    ///   - processInfoProvider: The provider for environment variable access. Defaults to `.default`.
    ///   - gitRemoteProvider: The provider for git remote URL access. Defaults to
    /// `GitRemoteProviderDefault()`.
    /// - Returns: An instance of ``GitProviderDetection``.
    public static func makeDefault(
        processInfoProvider: any ProcessInfoProvider = .default,
        gitRemoteProvider: any GitRemoteProvider = GitRemoteProviderDefault()
    ) -> any GitProviderDetection {
        GitProviderDetectionDefault(
            processInfoProvider: processInfoProvider,
            gitRemoteProvider: gitRemoteProvider
        )
    }
}
