/// A protocol defining access to CI/CD environment variables in a provider-agnostic way.
public protocol EnvironmentVariables: Sendable {
    /// The base branch reference (e.g. "main").
    var baseRef: String? { get }

    /// The source branch name for merge/pull requests.
    var headRef: String? { get }

    /// The full commit SHA.
    var commitSha: String? { get }

    /// The current branch or ref name.
    var commitRefName: String? { get }

    /// The project or repository path.
    var repository: String? { get }

    /// The API base URL.
    var apiUrl: String? { get }

    /// The server URL.
    var serverUrl: String? { get }

    /// The pipeline or run identifier.
    var pipelineId: String? { get }

    /// The current job name.
    var jobName: String? { get }

    /// The event that triggered the pipeline.
    var eventName: String? { get }

    /// Whether the current environment is a CI system.
    var isCI: String? { get }

    /// The user who triggered the pipeline.
    var actor: String? { get }

    /// Whether the current ref is protected.
    var refProtected: String? { get }

    /// The project working directory.
    var workspace: String? { get }

    /// Access any environment variable by key.
    subscript(key: String) -> String? { get }
}

/// Factory for creating ``EnvironmentVariables`` instances.
public enum EnvironmentVariablesFactory {}

extension String {
    /// Converts the string to a boolean value (`true`, `yes`, `1` → `true`, everything else → `false`).
    public func toBoolean() -> Bool {
        switch lowercased() {
        case "true", "yes", "1":
            true
        default:
            false
        }
    }
}
