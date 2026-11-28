/// The detected CI environment.
public enum CIEnvironment: Sendable, Equatable {
    case gitlabCI
    case githubCI
    case local
}
