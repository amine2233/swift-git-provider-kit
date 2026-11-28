import Foundation

public struct SemanticVersion: CustomStringConvertible {
    public let major: Int
    public let minor: Int
    public let patch: Int

    public init(major: Int, minor: Int, patch: Int) {
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    public var description: String {
        "\(major).\(minor).\(patch)"
    }

    public func bumpMajor() -> SemanticVersion {
        SemanticVersion(major: major + 1, minor: 0, patch: 0)
    }

    public func bumpMinor() -> SemanticVersion {
        SemanticVersion(major: major, minor: minor + 1, patch: 0)
    }

    public func bumpPatch() -> SemanticVersion {
        SemanticVersion(major: major, minor: minor, patch: patch + 1)
    }
}

public enum BumpType: String {
    case major
    case minor
    case patch
}
