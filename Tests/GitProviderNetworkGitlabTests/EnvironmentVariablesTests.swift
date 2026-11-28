import GitProviderNetwork
import GitProviderNetworkGitlab
import Testing

private struct ProcessInfoProviderMock: ProcessInfoProvider {
    let environment: [String: String]

    subscript(key: String) -> String? {
        environment[key]
    }
}

@Suite("EnvironmentVariables GitLab")
struct EnvironmentVariablesTests {
    // MARK: - Common Protocol Properties

    @Test("baseRef returns CI_DEFAULT_BRANCH value")
    func baseRefReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_DEFAULT_BRANCH": "main"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.baseRef == "main")
    }

    @Test("baseRef returns nil when CI_DEFAULT_BRANCH is not set")
    func baseRefReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.baseRef == nil)
    }

    @Test("headRef returns CI_MERGE_REQUEST_SOURCE_BRANCH_NAME value")
    func headRefReturnsValue() {
        let mock =
            ProcessInfoProviderMock(environment: ["CI_MERGE_REQUEST_SOURCE_BRANCH_NAME": "feature/xyz"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.headRef == "feature/xyz")
    }

    @Test("headRef returns nil when not set")
    func headRefReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.headRef == nil)
    }

    @Test("commitSha returns CI_COMMIT_SHA value")
    func commitShaReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_COMMIT_SHA": "abc123def456"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.commitSha == "abc123def456")
    }

    @Test("commitSha returns nil when not set")
    func commitShaReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.commitSha == nil)
    }

    @Test("commitRefName returns CI_COMMIT_REF_NAME value")
    func commitRefNameReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_COMMIT_REF_NAME": "feature/add-env"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.commitRefName == "feature/add-env")
    }

    @Test("commitRefName returns nil when not set")
    func commitRefNameReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.commitRefName == nil)
    }

    @Test("repository returns CI_PROJECT_PATH value")
    func repositoryReturnsValue() {
        let mock =
            ProcessInfoProviderMock(environment: ["CI_PROJECT_PATH": "intech/swift-packages/gitlab-network"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.repository == "intech/swift-packages/gitlab-network")
    }

    @Test("repository returns nil when not set")
    func repositoryReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.repository == nil)
    }

    @Test("apiUrl returns CI_API_V4_URL value")
    func apiUrlReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_API_V4_URL": "https://gitlab.com/api/v4"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.apiUrl == "https://gitlab.com/api/v4")
    }

    @Test("apiUrl returns nil when not set")
    func apiUrlReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.apiUrl == nil)
    }

    @Test("serverUrl returns CI_SERVER_URL value")
    func serverUrlReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_SERVER_URL": "https://gitlab.com"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.serverUrl == "https://gitlab.com")
    }

    @Test("serverUrl returns nil when not set")
    func serverUrlReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.serverUrl == nil)
    }

    @Test("pipelineId returns CI_PIPELINE_ID value")
    func pipelineIdReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_PIPELINE_ID": "2450310132"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.pipelineId == "2450310132")
    }

    @Test("pipelineId returns nil when not set")
    func pipelineIdReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.pipelineId == nil)
    }

    @Test("jobName returns CI_JOB_NAME value")
    func jobNameReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_JOB_NAME": "build"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.jobName == "build")
    }

    @Test("jobName returns nil when not set")
    func jobNameReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.jobName == nil)
    }

    @Test("eventName returns CI_PIPELINE_SOURCE value")
    func eventNameReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_PIPELINE_SOURCE": "merge_request_event"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.eventName == "merge_request_event")
    }

    @Test("eventName returns nil when not set")
    func eventNameReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.eventName == nil)
    }

    @Test("isCI returns CI value")
    func isCIReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI": "true"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.isCI == "true")
    }

    @Test("isCI returns nil when not set")
    func isCIReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.isCI == nil)
    }

    @Test("actor returns GITLAB_USER_LOGIN value")
    func actorReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITLAB_USER_LOGIN": "amine2233"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.actor == "amine2233")
    }

    @Test("actor returns nil when not set")
    func actorReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.actor == nil)
    }

    @Test("refProtected returns CI_COMMIT_REF_PROTECTED value")
    func refProtectedReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_COMMIT_REF_PROTECTED": "true"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.refProtected == "true")
    }

    @Test("refProtected returns nil when not set")
    func refProtectedReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.refProtected == nil)
    }

    @Test("workspace returns CI_PROJECT_DIR value")
    func workspaceReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_PROJECT_DIR": "/builds/project"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.workspace == "/builds/project")
    }

    @Test("workspace returns nil when not set")
    func workspaceReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut.workspace == nil)
    }

    // MARK: - Subscript

    @Test("subscript returns value for key")
    func subscriptReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_PROJECT_ID": "42"])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut["CI_PROJECT_ID"] == "42")
    }

    @Test("subscript returns nil for missing key")
    func subscriptReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGitlab(processInfoProvider: mock)
        #expect(sut["MISSING_KEY"] == nil)
    }

    // MARK: - GitLab-Specific Properties

    @Test("mergeRequestIID returns CI_MERGE_REQUEST_IID value")
    func mergeRequestIIDReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_MERGE_REQUEST_IID": "37"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.mergeRequestIID == "37")
    }

    @Test("mergeRequestIID returns nil when not set")
    func mergeRequestIIDReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.mergeRequestIID == nil)
    }

    @Test("mergeRequestTitle returns CI_MERGE_REQUEST_TITLE value")
    func mergeRequestTitleReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_MERGE_REQUEST_TITLE": "feat: add env vars"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.mergeRequestTitle == "feat: add env vars")
    }

    @Test("mergeRequestTitle returns nil when not set")
    func mergeRequestTitleReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.mergeRequestTitle == nil)
    }

    @Test("projectId returns CI_PROJECT_ID value")
    func projectIdReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_PROJECT_ID": "66511609"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.projectId == "66511609")
    }

    @Test("projectId returns nil when not set")
    func projectIdReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.projectId == nil)
    }

    @Test("projectName returns CI_PROJECT_NAME value")
    func projectNameReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_PROJECT_NAME": "gitlab-network"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.projectName == "gitlab-network")
    }

    @Test("projectName returns nil when not set")
    func projectNameReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.projectName == nil)
    }

    @Test("projectNamespace returns CI_PROJECT_NAMESPACE value")
    func projectNamespaceReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_PROJECT_NAMESPACE": "intech/swift-packages"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.projectNamespace == "intech/swift-packages")
    }

    @Test("projectNamespace returns nil when not set")
    func projectNamespaceReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.projectNamespace == nil)
    }

    @Test("commitShortSha returns CI_COMMIT_SHORT_SHA value")
    func commitShortShaReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_COMMIT_SHORT_SHA": "672d5b7d"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.commitShortSha == "672d5b7d")
    }

    @Test("commitShortSha returns nil when not set")
    func commitShortShaReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.commitShortSha == nil)
    }

    @Test("commitMessage returns CI_COMMIT_MESSAGE value")
    func commitMessageReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_COMMIT_MESSAGE": "feat: add env vars"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.commitMessage == "feat: add env vars")
    }

    @Test("commitMessage returns nil when not set")
    func commitMessageReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.commitMessage == nil)
    }

    @Test("pipelineUrl returns CI_PIPELINE_URL value")
    func pipelineUrlReturnsValue() {
        let mock =
            ProcessInfoProviderMock(
                environment: ["CI_PIPELINE_URL": "https://gitlab.com/project/-/pipelines/123"]
            )
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.pipelineUrl == "https://gitlab.com/project/-/pipelines/123")
    }

    @Test("pipelineUrl returns nil when not set")
    func pipelineUrlReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.pipelineUrl == nil)
    }

    @Test("jobId returns CI_JOB_ID value")
    func jobIdReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI_JOB_ID": "13903006141"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.jobId == "13903006141")
    }

    @Test("jobId returns nil when not set")
    func jobIdReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.jobId == nil)
    }

    @Test("jobUrl returns CI_JOB_URL value")
    func jobUrlReturnsValue() {
        let mock =
            ProcessInfoProviderMock(environment: ["CI_JOB_URL": "https://gitlab.com/project/-/jobs/123"])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.jobUrl == "https://gitlab.com/project/-/jobs/123")
    }

    @Test("jobUrl returns nil when not set")
    func jobUrlReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGitlab(processInfoProvider: mock)
        #expect(sut.jobUrl == nil)
    }
}
