import GitProviderNetwork
import GitProviderNetworkDetection
import Testing

private struct ProcessInfoProviderMock: ProcessInfoProvider {
    let environment: [String: String]

    subscript(key: String) -> String? {
        environment[key]
    }
}

private struct GitRemoteProviderMock: GitRemoteProvider {
    let url: String?
    let shouldThrow: Bool

    init(url: String? = nil, shouldThrow: Bool = false) {
        self.url = url
        self.shouldThrow = shouldThrow
    }

    func remoteOriginURL() throws -> String? {
        if shouldThrow {
            throw GitProviderNetworkError(
                code: GitProviderNetworkErrorCode(rawValue: "test_error"),
                message: "mock error"
            )
        }
        return url
    }
}

// MARK: - CI Environment Detection

@Suite("CI Environment Detection")
struct CIEnvironmentDetectionTests {
    @Test("detects GitLab CI when GITLAB_CI is true")
    func detectGitlabCI() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: ["GITLAB_CI": "true"]),
            gitRemoteProvider: GitRemoteProviderMock()
        )
        #expect(sut.detectCIEnvironment() == .gitlabCI)
    }

    @Test("detects GitHub CI when GITHUB_ACTIONS is true")
    func detectGithubCI() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: ["GITHUB_ACTIONS": "true"]),
            gitRemoteProvider: GitRemoteProviderMock()
        )
        #expect(sut.detectCIEnvironment() == .githubCI)
    }

    @Test("detects local when no CI env vars are set")
    func detectLocal() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock()
        )
        #expect(sut.detectCIEnvironment() == .local)
    }

    @Test("detects local when GITLAB_CI is false")
    func detectLocalWhenFalse() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: ["GITLAB_CI": "false"]),
            gitRemoteProvider: GitRemoteProviderMock()
        )
        #expect(sut.detectCIEnvironment() == .local)
    }

    @Test("GitLab wins when both CI vars are set")
    func detectGitlabWhenBothSet() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [
                "GITLAB_CI": "true",
                "GITHUB_ACTIONS": "true"
            ]),
            gitRemoteProvider: GitRemoteProviderMock()
        )
        #expect(sut.detectCIEnvironment() == .gitlabCI)
    }
}

// MARK: - Repository Provider Detection

@Suite("Repository Provider Detection")
struct RepositoryProviderDetectionTests {
    @Test("detects GitLab from CI env")
    func detectGitlabFromCI() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: ["GITLAB_CI": "true"]),
            gitRemoteProvider: GitRemoteProviderMock()
        )
        #expect(try sut.detectRepositoryProvider() == .gitlab)
    }

    @Test("detects GitHub from CI env")
    func detectGithubFromCI() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: ["GITHUB_ACTIONS": "true"]),
            gitRemoteProvider: GitRemoteProviderMock()
        )
        #expect(try sut.detectRepositoryProvider() == .github)
    }

    @Test("detects GitHub from HTTPS remote URL")
    func detectGithubHTTPS() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: "https://github.com/owner/repo.git")
        )
        #expect(try sut.detectRepositoryProvider() == .github)
    }

    @Test("detects GitHub from SSH remote URL")
    func detectGithubSSH() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: "git@github.com:owner/repo.git")
        )
        #expect(try sut.detectRepositoryProvider() == .github)
    }

    @Test("detects GitLab from HTTPS remote URL")
    func detectGitlabHTTPS() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: "https://gitlab.com/owner/repo.git")
        )
        #expect(try sut.detectRepositoryProvider() == .gitlab)
    }

    @Test("detects GitLab from SSH remote URL")
    func detectGitlabSSH() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: "git@gitlab.com:owner/repo.git")
        )
        #expect(try sut.detectRepositoryProvider() == .gitlab)
    }

    @Test("throws when remote URL is unknown provider")
    func throwsOnUnknownRemote() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: "https://bitbucket.org/owner/repo")
        )
        #expect(throws: GitProviderNetworkError.self) {
            try sut.detectRepositoryProvider()
        }
    }

    @Test("throws when no remote is available")
    func throwsOnNoRemote() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: nil)
        )
        #expect(throws: GitProviderNetworkError.self) {
            try sut.detectRepositoryProvider()
        }
    }

    @Test("throws when remote provider throws")
    func throwsOnRemoteError() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(shouldThrow: true)
        )
        #expect(throws: GitProviderNetworkError.self) {
            try sut.detectRepositoryProvider()
        }
    }

    @Test("detects GitHub from case-insensitive remote URL")
    func detectGithubCaseInsensitive() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: "https://GITHUB.COM/owner/repo.git")
        )
        #expect(try sut.detectRepositoryProvider() == .github)
    }

    @Test("detects GitLab from SSH protocol URL")
    func detectGitlabSSHProtocol() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: "ssh://git@gitlab.com/owner/repo.git")
        )
        #expect(try sut.detectRepositoryProvider() == .gitlab)
    }
}

// MARK: - Full Detection

@Suite("Full Detection")
struct FullDetectionTests {
    @Test("detects GitHub CI with GitHub repo")
    func githubCIGithubRepo() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: ["GITHUB_ACTIONS": "true"]),
            gitRemoteProvider: GitRemoteProviderMock(url: "https://github.com/owner/repo.git")
        )
        let result = try sut.detect()
        #expect(result.ciEnvironment == .githubCI)
        #expect(result.repositoryProvider == .github)
    }

    @Test("detects GitLab CI with GitLab repo")
    func gitlabCIGitlabRepo() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: ["GITLAB_CI": "true"]),
            gitRemoteProvider: GitRemoteProviderMock(url: "https://gitlab.com/owner/repo.git")
        )
        let result = try sut.detect()
        #expect(result.ciEnvironment == .gitlabCI)
        #expect(result.repositoryProvider == .gitlab)
    }

    @Test("detects local with GitLab repo from remote")
    func localGitlabRepo() throws {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: "https://gitlab.com/owner/repo.git")
        )
        let result = try sut.detect()
        #expect(result.ciEnvironment == .local)
        #expect(result.repositoryProvider == .gitlab)
    }

    @Test("throws when no CI and no remote")
    func throwsOnNoCINoRemote() {
        let sut = GitProviderDetectionFactory.makeDefault(
            processInfoProvider: ProcessInfoProviderMock(environment: [:]),
            gitRemoteProvider: GitRemoteProviderMock(url: nil)
        )
        #expect(throws: GitProviderNetworkError.self) {
            try sut.detect()
        }
    }
}
