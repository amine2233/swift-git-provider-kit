import Foundation

// MARK: - TagRelease

public struct TagRelease: Decodable, Sendable {
    public let tagName, description: String

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case description
    }

    public init(tagName: String, description: String) {
        self.tagName = tagName
        self.description = description
    }
}

// MARK: - Tag

public struct Tag: Decodable, Sendable {
    public let commit: Commit
    public let release: TagRelease?
    public let name, target: String
    public let message: String?
    public let protected: Bool
    public let createdAt: String?

    public init(
        commit: Commit,
        release: TagRelease,
        name: String,
        target: String,
        message: String?,
        protected: Bool,
        createdAt: String
    ) {
        self.commit = commit
        self.release = release
        self.name = name
        self.target = target
        self.message = message
        self.protected = protected
        self.createdAt = createdAt
    }

    enum CodingKeys: String, CodingKey {
        case commit
        case release
        case name
        case target
        case message
        case protected
        case createdAt = "created_at"
    }
}
