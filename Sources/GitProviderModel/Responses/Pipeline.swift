import Foundation

// MARK: - Pipelines

public struct Pipelines: Decodable, Sendable {
    public let id, iid, projectID: Int
    public let status, source, ref, sha: String
    public let name: String
    public let webURL: String
    public let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case iid
        case projectID = "project_id"
        case status, source, ref, sha, name
        case webURL = "web_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Pipeline

public struct Pipeline: Decodable, Sendable {
    public let id, iid, projectID: Int
    public let sha, ref, status: String
    public let source, name: String?
    public let createdAt, updatedAt: String
    public let webURL: String
    public let beforeSHA: String
    public let tag: Bool
    public let yamlErrors: String?
    public let user: User
    public let startedAt, finishedAt: String?
    public let committedAt: String?
    public let duration, queuedDuration: Double?
    public let coverage: String?
    public let detailedStatus: DetailedStatus?

    enum CodingKeys: String, CodingKey {
        case id
        case iid
        case projectID = "project_id"
        case name, sha, ref, status, source
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case webURL = "web_url"
        case beforeSHA = "before_sha"
        case tag
        case yamlErrors = "yaml_errors"
        case user
        case startedAt = "started_at"
        case finishedAt = "finished_at"
        case committedAt = "committed_at"
        case duration
        case queuedDuration = "queued_duration"
        case coverage
        case detailedStatus = "detailed_status"
    }
}

// MARK: - DetailedStatus

public struct DetailedStatus: Decodable, Sendable {
    public let icon, text, label, group: String
    public let tooltip: String
    public let hasDetails: Bool
    public let detailsPath: String
    public let illustration: String?
    public let favicon: String

    enum CodingKeys: String, CodingKey {
        case icon
        case text
        case label
        case group
        case tooltip
        case hasDetails = "has_details"
        case detailsPath = "details_path"
        case illustration, favicon
    }
}

// MARK: - User

public struct User: Decodable, Sendable {
    public let id: Int
    public let username, name, state: String
    public let avatarURL: String
    public let webURL: String

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case name
        case state
        case avatarURL = "avatar_url"
        case webURL = "web_url"
    }
}
