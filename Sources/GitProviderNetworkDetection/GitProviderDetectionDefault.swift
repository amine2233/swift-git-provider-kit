import GitProviderNetwork

struct GitProviderDetectionDefault: GitProviderDetection {
    private let processInfoProvider: any ProcessInfoProvider
    private let gitRemoteProvider: any GitRemoteProvider

    init(
        processInfoProvider: any ProcessInfoProvider = ProcessInfoProviderDefault(),
        gitRemoteProvider: any GitRemoteProvider = GitRemoteProviderDefault()
    ) {
        self.processInfoProvider = processInfoProvider
        self.gitRemoteProvider = gitRemoteProvider
    }

    func detectCIEnvironment() -> CIEnvironment {
        if processInfoProvider["GITLAB_CI"]?.toBoolean() == true {
            return .gitlabCI
        }
        if processInfoProvider["GITHUB_ACTIONS"]?.toBoolean() == true {
            return .githubCI
        }
        return .local
    }

    func detectRepositoryProvider() throws -> GitProvider {
        // Primary: infer from CI environment
        switch detectCIEnvironment() {
        case .gitlabCI:
            return .gitlab
        case .githubCI:
            return .github
        case .local:
            break
        }

        // Fallback: parse git remote URL
        if let url = try? gitRemoteProvider.remoteOriginURL(),
           let provider = parseProvider(from: url) {
            return provider
        }

        throw GitProviderNetworkError(
            code: .noProviderDetected,
            message: "No CI environment detected and no GitHub/GitLab remote configured"
        )
    }

    func detect() throws -> GitProviderDetectionResult {
        try GitProviderDetectionResult(
            ciEnvironment: detectCIEnvironment(),
            repositoryProvider: detectRepositoryProvider()
        )
    }

    // MARK: - Private

    private func parseProvider(from urlString: String) -> GitProvider? {
        let lowercased = urlString.lowercased()
        if lowercased.contains("github.com") {
            return .github
        }
        if lowercased.contains("gitlab.com") {
            return .gitlab
        }
        return nil
    }
}
