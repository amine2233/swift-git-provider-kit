import GitProviderNetwork

/// A factory that creates instances of `EnvironmentVariables` for GitHub Actions.
extension EnvironmentVariablesFactory {
    /// Creates and returns an instance of `EnvironmentVariables` for GitHub Actions.
    ///
    /// - Parameters:
    ///   - processInfoProvider: The provider for environment variable access. Defaults to `.default`.
    /// - Returns: An instance of `EnvironmentVariables`.
    public static func makeGithub(
        processInfoProvider: any ProcessInfoProvider = .default
    ) -> any EnvironmentVariables {
        EnvironmentVariablesGithub(processInfoProvider: processInfoProvider)
    }
}

extension EnvironmentVariables where Self == EnvironmentVariablesGithub {
    /// A GitHub-specific environment variables instance.
    public static var github: any EnvironmentVariables {
        EnvironmentVariablesFactory.makeGithub()
    }
}

public struct EnvironmentVariablesGithub: EnvironmentVariables {
    private let processInfoProvider: any ProcessInfoProvider

    public init(processInfoProvider: any ProcessInfoProvider = ProcessInfoProviderDefault()) {
        self.processInfoProvider = processInfoProvider
    }

    public var baseRef: String? {
        processInfoProvider["GITHUB_BASE_REF"]
    }

    public var headRef: String? {
        processInfoProvider["GITHUB_HEAD_REF"]
    }

    public var commitSha: String? {
        processInfoProvider["GITHUB_SHA"]
    }

    public var commitRefName: String? {
        processInfoProvider["GITHUB_REF_NAME"]
    }

    public var repository: String? {
        processInfoProvider["GITHUB_REPOSITORY"]
    }

    public var apiUrl: String? {
        processInfoProvider["GITHUB_API_URL"]
    }

    public var serverUrl: String? {
        processInfoProvider["GITHUB_SERVER_URL"]
    }

    public var pipelineId: String? {
        processInfoProvider["GITHUB_RUN_ID"]
    }

    public var jobName: String? {
        processInfoProvider["GITHUB_JOB"]
    }

    public var eventName: String? {
        processInfoProvider["GITHUB_EVENT_NAME"]
    }

    public var isCI: String? {
        processInfoProvider["CI"]
    }

    public var actor: String? {
        processInfoProvider["GITHUB_ACTOR"]
    }

    public var refProtected: String? {
        processInfoProvider["GITHUB_REF_PROTECTED"]
    }

    public var workspace: String? {
        processInfoProvider["GITHUB_WORKSPACE"]
    }

    public subscript(key: String) -> String? {
        processInfoProvider[key]
    }
}

// MARK: - GitHub-Specific Properties

extension EnvironmentVariablesGithub {
    /// The repository owner.
    public var repositoryOwner: String? {
        self["GITHUB_REPOSITORY_OWNER"]
    }

    /// The run number.
    public var runNumber: String? {
        self["GITHUB_RUN_NUMBER"]
    }

    /// The run attempt number.
    public var runAttempt: String? {
        self["GITHUB_RUN_ATTEMPT"]
    }

    /// The workflow name.
    public var workflow: String? {
        self["GITHUB_WORKFLOW"]
    }

    /// The gitlabCI that will know if we are running on gitlab-ci
    public var gitlabCI: String? {
        self["GITLAB_CI"]
    }
}
