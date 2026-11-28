import GitProviderNetwork

/// A factory that creates instances of `EnvironmentVariables` for GitLab CI.
extension EnvironmentVariablesFactory {
    /// Creates and returns an instance of `EnvironmentVariables` for GitLab CI.
    ///
    /// - Parameters:
    ///   - processInfoProvider: The provider for environment variable access. Defaults to `.default`.
    /// - Returns: An instance of `EnvironmentVariables`.
    public static func makeGitlab(
        processInfoProvider: any ProcessInfoProvider = .default
    ) -> any EnvironmentVariables {
        EnvironmentVariablesGitlab(processInfoProvider: processInfoProvider)
    }
}

extension EnvironmentVariables where Self == EnvironmentVariablesGitlab {
    /// A GitLab-specific environment variables instance.
    public static var gitlab: any EnvironmentVariables {
        EnvironmentVariablesFactory.makeGitlab()
    }
}

public struct EnvironmentVariablesGitlab: EnvironmentVariables {
    private let processInfoProvider: any ProcessInfoProvider

    public init(processInfoProvider: any ProcessInfoProvider = ProcessInfoProviderDefault()) {
        self.processInfoProvider = processInfoProvider
    }

    public var baseRef: String? {
        processInfoProvider["CI_DEFAULT_BRANCH"]
    }

    public var headRef: String? {
        processInfoProvider["CI_MERGE_REQUEST_SOURCE_BRANCH_NAME"]
    }

    public var commitSha: String? {
        processInfoProvider["CI_COMMIT_SHA"]
    }

    public var commitRefName: String? {
        processInfoProvider["CI_COMMIT_REF_NAME"]
    }

    public var repository: String? {
        processInfoProvider["CI_PROJECT_PATH"]
    }

    public var apiUrl: String? {
        processInfoProvider["CI_API_V4_URL"]
    }

    public var serverUrl: String? {
        processInfoProvider["CI_SERVER_URL"]
    }

    public var pipelineId: String? {
        processInfoProvider["CI_PIPELINE_ID"]
    }

    public var jobName: String? {
        processInfoProvider["CI_JOB_NAME"]
    }

    public var eventName: String? {
        processInfoProvider["CI_PIPELINE_SOURCE"]
    }

    public var isCI: String? {
        processInfoProvider["CI"]
    }

    public var actor: String? {
        processInfoProvider["GITLAB_USER_LOGIN"]
    }

    public var refProtected: String? {
        processInfoProvider["CI_COMMIT_REF_PROTECTED"]
    }

    public var workspace: String? {
        processInfoProvider["CI_PROJECT_DIR"]
    }

    public subscript(key: String) -> String? {
        processInfoProvider[key]
    }
}

// MARK: - GitLab-Specific Properties

extension EnvironmentVariablesGitlab {
    /// The merge request internal ID.
    public var mergeRequestIID: String? {
        self["CI_MERGE_REQUEST_IID"]
    }

    /// The merge request title.
    public var mergeRequestTitle: String? {
        self["CI_MERGE_REQUEST_TITLE"]
    }

    /// The GitLab project ID.
    public var projectId: String? {
        self["CI_PROJECT_ID"]
    }

    /// The GitLab project name.
    public var projectName: String? {
        self["CI_PROJECT_NAME"]
    }

    /// The GitLab project namespace.
    public var projectNamespace: String? {
        self["CI_PROJECT_NAMESPACE"]
    }

    /// The short commit SHA.
    public var commitShortSha: String? {
        self["CI_COMMIT_SHORT_SHA"]
    }

    /// The full commit message.
    public var commitMessage: String? {
        self["CI_COMMIT_MESSAGE"]
    }

    /// The pipeline URL.
    public var pipelineUrl: String? {
        self["CI_PIPELINE_URL"]
    }

    /// The job ID.
    public var jobId: String? {
        self["CI_JOB_ID"]
    }

    /// The job URL.
    public var jobUrl: String? {
        self["CI_JOB_URL"]
    }

    /// The githubActions that will know if we are running on github-actions
    public var githubActions: String? {
        self["GITHUB_ACTIONS"]
    }

    /// The project ID
    public var projectID: String? {
        self["CI_PROJECT_ID"]
    }
}
