import Foundation

// MARK: - Project

public struct Project: Codable, Sendable {
    public let id: Int
    public let description: String?
    public let name, nameWithNamespace, path, pathWithNamespace: String
    public let createdAt: String
    public let defaultBranch: String
    public let tagList, topics: [String]
    public let sshURLToRepo: String
    public let httpURLToRepo: String
    public let webURL: String
    public let readmeURL: String?
    public let forksCount: Int?
    public let avatarURL: URL?
    public let starCount: Int
    public let lastActivityAt: String
    public let namespace: Namespace

    enum CodingKeys: String, CodingKey {
        case id
        case description
        case name
        case nameWithNamespace = "name_with_namespace"
        case path
        case pathWithNamespace = "path_with_namespace"
        case createdAt = "created_at"
        case defaultBranch = "default_branch"
        case tagList = "tag_list"
        case topics
        case sshURLToRepo = "ssh_url_to_repo"
        case httpURLToRepo = "http_url_to_repo"
        case webURL = "web_url"
        case readmeURL = "readme_url"
        case forksCount = "forks_count"
        case avatarURL = "avatar_url"
        case starCount = "star_count"
        case lastActivityAt = "last_activity_at"
        case namespace
    }

    init(
        id: Int,
        description: String?,
        name: String,
        nameWithNamespace: String,
        path: String,
        pathWithNamespace: String,
        createdAt: String,
        defaultBranch: String,
        tagList: [String],
        topics: [String],
        sshURLToRepo: String,
        httpURLToRepo: String,
        webURL: String,
        readmeURL: String?,
        forksCount: Int,
        avatarURL: URL?,
        starCount: Int,
        lastActivityAt: String,
        namespace: Namespace
    ) {
        self.id = id
        self.description = description
        self.name = name
        self.nameWithNamespace = nameWithNamespace
        self.path = path
        self.pathWithNamespace = pathWithNamespace
        self.createdAt = createdAt
        self.defaultBranch = defaultBranch
        self.tagList = tagList
        self.topics = topics
        self.sshURLToRepo = sshURLToRepo
        self.httpURLToRepo = httpURLToRepo
        self.webURL = webURL
        self.readmeURL = readmeURL
        self.forksCount = forksCount
        self.avatarURL = avatarURL
        self.starCount = starCount
        self.lastActivityAt = lastActivityAt
        self.namespace = namespace
    }
}

// MARK: - Namespace

public struct Namespace: Codable, Sendable {
    public let id: Int
    public let name, path: String
    public let kind: Kind
    public let fullPath: String?
    public let parentID: Int?
    public let avatarURL: String?
    public let webURL: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case path
        case kind
        case fullPath = "full_path"
        case parentID = "parent_id"
        case avatarURL = "avatar_url"
        case webURL = "web_url"
    }

    init(
        id: Int,
        name: String,
        path: String,
        kind: Kind,
        fullPath: String,
        parentID: Int?,
        avatarURL: String?,
        webURL: String
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.kind = kind
        self.fullPath = fullPath
        self.parentID = parentID
        self.avatarURL = avatarURL
        self.webURL = webURL
    }
}

public enum Kind: String, Codable, Sendable {
    case group
    case user
}
