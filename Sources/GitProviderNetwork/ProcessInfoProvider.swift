import Foundation

/// A protocol that provides access to environment variables.
public protocol ProcessInfoProvider: Sendable {
    subscript(key: String) -> String? { get }
}

/// Default implementation that reads from `ProcessInfo.processInfo.environment`.
public struct ProcessInfoProviderDefault: ProcessInfoProvider {
    public init() {}

    public subscript(key: String) -> String? {
        ProcessInfo.processInfo.environment[key]
    }
}

extension ProcessInfoProvider where Self == ProcessInfoProviderDefault {
    /// The default process info provider backed by `ProcessInfo.processInfo`.
    public static var `default`: any ProcessInfoProvider {
        ProcessInfoProviderDefault()
    }
}
