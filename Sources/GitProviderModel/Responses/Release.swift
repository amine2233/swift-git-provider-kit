import Foundation

// MARK: - Release

public struct Release: Decodable, Sendable {
    public let tagName, description, name, createdAt: String
    public let releasedAt: String
    public let author: Author
    public let commit: Commit
    public let milestones: [Milestone]?
    public let commitPath, tagPath: String?
    public let evidenceSHA: String?
    public let assets: Assets

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case description, name
        case createdAt = "created_at"
        case releasedAt = "released_at"
        case author, commit, milestones
        case commitPath = "commit_path"
        case tagPath = "tag_path"
        case evidenceSHA = "evidence_sha"
        case assets
    }

    public init(
        tagName: String,
        description: String,
        name: String,
        createdAt: String,
        releasedAt: String,
        author: Author,
        commit: Commit,
        milestones: [Milestone]?,
        commitPath: String?,
        tagPath: String?,
        evidenceSHA: String?,
        assets: Assets
    ) {
        self.tagName = tagName
        self.description = description
        self.name = name
        self.createdAt = createdAt
        self.releasedAt = releasedAt
        self.author = author
        self.commit = commit
        self.milestones = milestones
        self.commitPath = commitPath
        self.tagPath = tagPath
        self.evidenceSHA = evidenceSHA
        self.assets = assets
    }
}

// MARK: - Assets

public struct Assets: Decodable, Sendable {
    public let count: Int
    public let sources: [Source]
    public let links: [Link]
    public let evidenceFilePath: String?

    enum CodingKeys: String, CodingKey {
        case count
        case sources
        case links
        case evidenceFilePath = "evidence_file_path"
    }

    public init(
        count: Int,
        sources: [Source],
        links: [Link],
        evidenceFilePath: String?
    ) {
        self.count = count
        self.sources = sources
        self.links = links
        self.evidenceFilePath = evidenceFilePath
    }
}

// MARK: - Link

public struct Link: Decodable, Sendable {
    public let id: Int
    public let name: String
    public let url: String
    public let linkType: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case url
        case linkType = "link_type"
    }

    public init(id: Int, name: String, url: String, linkType: String) {
        self.id = id
        self.name = name
        self.url = url
        self.linkType = linkType
    }
}

// MARK: - Source

public struct Source: Decodable, Sendable {
    public let format: String
    public let url: String

    public init(format: String, url: String) {
        self.format = format
        self.url = url
    }
}

// MARK: - Author

public struct Author: Decodable, Sendable {
    public let id: Int
    public let name, username, state: String
    public let avatarURL, webURL: String
    public let locked: Bool?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case username
        case state
        case avatarURL = "avatar_url"
        case webURL = "web_url"
        case locked
    }

    public init(
        id: Int,
        name: String,
        username: String,
        state: String,
        avatarURL: String,
        webURL: String,
        locked: Bool?
    ) {
        self.id = id
        self.name = name
        self.username = username
        self.state = state
        self.avatarURL = avatarURL
        self.webURL = webURL
        self.locked = locked
    }
}

// MARK: - Commit

public struct Commit: Decodable, Sendable {
    public let id, shortID, title, createdAt: String
    public let parentIDS: [String]
    public let message, authorName, authorEmail, authoredDate: String
    public let committerName, committerEmail, committedDate: String

    enum CodingKeys: String, CodingKey {
        case id
        case shortID = "short_id"
        case title
        case createdAt = "created_at"
        case parentIDS = "parent_ids"
        case message
        case authorName = "author_name"
        case authorEmail = "author_email"
        case authoredDate = "authored_date"
        case committerName = "committer_name"
        case committerEmail = "committer_email"
        case committedDate = "committed_date"
    }

    public init(
        id: String,
        shortID: String,
        title: String,
        createdAt: String,
        parentIDS: [String],
        message: String,
        authorName: String,
        authorEmail: String,
        authoredDate: String,
        committerName: String,
        committerEmail: String,
        committedDate: String
    ) {
        self.id = id
        self.shortID = shortID
        self.title = title
        self.createdAt = createdAt
        self.parentIDS = parentIDS
        self.message = message
        self.authorName = authorName
        self.authorEmail = authorEmail
        self.authoredDate = authoredDate
        self.committerName = committerName
        self.committerEmail = committerEmail
        self.committedDate = committedDate
    }
}

// MARK: - Milestone

public struct Milestone: Decodable, Sendable {
    public let id, iid, projectID: Int
    public let title, description, state, createdAt: String
    public let updatedAt, dueDate, startDate: String
    public let webURL: String
    public let issueStats: IssueStats

    enum CodingKeys: String, CodingKey {
        case id
        case iid
        case projectID = "project_id"
        case title, description, state
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case dueDate = "due_date"
        case startDate = "start_date"
        case webURL = "web_url"
        case issueStats = "issue_stats"
    }
}

// MARK: - IssueStats

public struct IssueStats: Decodable, Sendable {
    public let total: Int?
    public let closed: Int
}
