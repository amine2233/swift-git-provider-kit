import GitProviderNetwork
import GitProviderNetworkGithub
import Testing

private struct ProcessInfoProviderMock: ProcessInfoProvider {
    let environment: [String: String]

    subscript(key: String) -> String? {
        environment[key]
    }
}

@Suite("EnvironmentVariables GitHub")
struct EnvironmentVariablesTests {
    // MARK: - Common Protocol Properties

    @Test("baseRef returns GITHUB_BASE_REF value")
    func baseRefReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_BASE_REF": "main"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.baseRef == "main")
    }

    @Test("baseRef returns nil when GITHUB_BASE_REF is not set")
    func baseRefReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.baseRef == nil)
    }

    @Test("headRef returns GITHUB_HEAD_REF value")
    func headRefReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_HEAD_REF": "chore/see-env-variables"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.headRef == "chore/see-env-variables")
    }

    @Test("headRef returns nil when not set")
    func headRefReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.headRef == nil)
    }

    @Test("commitSha returns GITHUB_SHA value")
    func commitShaReturnsValue() {
        let mock =
            ProcessInfoProviderMock(environment: ["GITHUB_SHA": "e6a35e0ee9e68c140bfdc9771eea647577165020"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.commitSha == "e6a35e0ee9e68c140bfdc9771eea647577165020")
    }

    @Test("commitSha returns nil when not set")
    func commitShaReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.commitSha == nil)
    }

    @Test("commitRefName returns GITHUB_REF_NAME value")
    func commitRefNameReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_REF_NAME": "1/merge"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.commitRefName == "1/merge")
    }

    @Test("commitRefName returns nil when not set")
    func commitRefNameReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.commitRefName == nil)
    }

    @Test("repository returns GITHUB_REPOSITORY value")
    func repositoryReturnsValue() {
        let mock =
            ProcessInfoProviderMock(environment: ["GITHUB_REPOSITORY": "amine2233/swift-github-open-api"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.repository == "amine2233/swift-github-open-api")
    }

    @Test("repository returns nil when not set")
    func repositoryReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.repository == nil)
    }

    @Test("apiUrl returns GITHUB_API_URL value")
    func apiUrlReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_API_URL": "https://api.github.com"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.apiUrl == "https://api.github.com")
    }

    @Test("apiUrl returns nil when not set")
    func apiUrlReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.apiUrl == nil)
    }

    @Test("serverUrl returns GITHUB_SERVER_URL value")
    func serverUrlReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_SERVER_URL": "https://github.com"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.serverUrl == "https://github.com")
    }

    @Test("serverUrl returns nil when not set")
    func serverUrlReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.serverUrl == nil)
    }

    @Test("pipelineId returns GITHUB_RUN_ID value")
    func pipelineIdReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_RUN_ID": "24365151093"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.pipelineId == "24365151093")
    }

    @Test("pipelineId returns nil when not set")
    func pipelineIdReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.pipelineId == nil)
    }

    @Test("jobName returns GITHUB_JOB value")
    func jobNameReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_JOB": "print-env"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.jobName == "print-env")
    }

    @Test("jobName returns nil when not set")
    func jobNameReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.jobName == nil)
    }

    @Test("eventName returns GITHUB_EVENT_NAME value")
    func eventNameReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_EVENT_NAME": "pull_request"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.eventName == "pull_request")
    }

    @Test("eventName returns nil when not set")
    func eventNameReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.eventName == nil)
    }

    @Test("isCI returns CI value")
    func isCIReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["CI": "true"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.isCI == "true")
    }

    @Test("isCI returns nil when not set")
    func isCIReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.isCI == nil)
    }

    @Test("actor returns GITHUB_ACTOR value")
    func actorReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_ACTOR": "amine2233"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.actor == "amine2233")
    }

    @Test("actor returns nil when not set")
    func actorReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.actor == nil)
    }

    @Test("refProtected returns GITHUB_REF_PROTECTED value")
    func refProtectedReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_REF_PROTECTED": "false"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.refProtected == "false")
    }

    @Test("refProtected returns nil when not set")
    func refProtectedReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.refProtected == nil)
    }

    @Test("workspace returns GITHUB_WORKSPACE value")
    func workspaceReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_WORKSPACE": "/home/runner/work/repo/repo"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.workspace == "/home/runner/work/repo/repo")
    }

    @Test("workspace returns nil when not set")
    func workspaceReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut.workspace == nil)
    }

    // MARK: - Subscript

    @Test("subscript returns value for key")
    func subscriptReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_REPOSITORY": "owner/repo"])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut["GITHUB_REPOSITORY"] == "owner/repo")
    }

    @Test("subscript returns nil for missing key")
    func subscriptReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesFactory.makeGithub(processInfoProvider: mock)
        #expect(sut["MISSING_KEY"] == nil)
    }

    // MARK: - GitHub-Specific Properties

    @Test("repositoryOwner returns GITHUB_REPOSITORY_OWNER value")
    func repositoryOwnerReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_REPOSITORY_OWNER": "amine2233"])
        let sut = EnvironmentVariablesGithub(processInfoProvider: mock)
        #expect(sut.repositoryOwner == "amine2233")
    }

    @Test("repositoryOwner returns nil when not set")
    func repositoryOwnerReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGithub(processInfoProvider: mock)
        #expect(sut.repositoryOwner == nil)
    }

    @Test("runNumber returns GITHUB_RUN_NUMBER value")
    func runNumberReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_RUN_NUMBER": "1"])
        let sut = EnvironmentVariablesGithub(processInfoProvider: mock)
        #expect(sut.runNumber == "1")
    }

    @Test("runNumber returns nil when not set")
    func runNumberReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGithub(processInfoProvider: mock)
        #expect(sut.runNumber == nil)
    }

    @Test("runAttempt returns GITHUB_RUN_ATTEMPT value")
    func runAttemptReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_RUN_ATTEMPT": "1"])
        let sut = EnvironmentVariablesGithub(processInfoProvider: mock)
        #expect(sut.runAttempt == "1")
    }

    @Test("runAttempt returns nil when not set")
    func runAttemptReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGithub(processInfoProvider: mock)
        #expect(sut.runAttempt == nil)
    }

    @Test("workflow returns GITHUB_WORKFLOW value")
    func workflowReturnsValue() {
        let mock = ProcessInfoProviderMock(environment: ["GITHUB_WORKFLOW": "Print Environment Variables"])
        let sut = EnvironmentVariablesGithub(processInfoProvider: mock)
        #expect(sut.workflow == "Print Environment Variables")
    }

    @Test("workflow returns nil when not set")
    func workflowReturnsNil() {
        let mock = ProcessInfoProviderMock(environment: [:])
        let sut = EnvironmentVariablesGithub(processInfoProvider: mock)
        #expect(sut.workflow == nil)
    }
}
