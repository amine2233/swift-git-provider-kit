import Foundation

// MARK: - MergeRequestNote

public struct MergeRequestNote: Decodable, Sendable {
    public let id: Int
    public let body: String
    public let author: Author
    public let createdAt, updatedAt: String
    public let system: Bool
    public let noteableID: Int
    public let noteableType: String
    public let projectID: Int
    public let resolvable, confidential, welcomeInternal, imported: Bool
    public let importedFrom: String
    public let noteableIid: Int

    enum CodingKeys: String, CodingKey {
        case id
        case body
        case author
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case system
        case noteableID = "noteable_id"
        case noteableType = "noteable_type"
        case projectID = "project_id"
        case resolvable, confidential
        case welcomeInternal = "internal"
        case imported
        case importedFrom = "imported_from"
        case noteableIid = "noteable_iid"
    }

    public init(
        id: Int,
        body: String,
        author: Author,
        createdAt: String,
        updatedAt: String,
        system: Bool,
        noteableID: Int,
        noteableType: String,
        projectID: Int,
        resolvable: Bool,
        confidential: Bool,
        welcomeInternal: Bool,
        imported: Bool,
        importedFrom: String,
        noteableIid: Int
    ) {
        self.id = id
        self.body = body
        self.author = author
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.system = system
        self.noteableID = noteableID
        self.noteableType = noteableType
        self.projectID = projectID
        self.resolvable = resolvable
        self.confidential = confidential
        self.welcomeInternal = welcomeInternal
        self.imported = imported
        self.importedFrom = importedFrom
        self.noteableIid = noteableIid
    }
}

// MARK: - Version

public struct MergeRequestVersion: Decodable, Sendable {
    public let id: Int
    public let headCommitSHA, baseCommitSHA, startCommitSHA, createdAt: String
    public let mergeRequestID: Int
    public let state, realSize, patchIDSHA: String
    public let commits: [Commit]?
    public let diffs: [Diff]?

    enum CodingKeys: String, CodingKey {
        case id
        case headCommitSHA = "head_commit_sha"
        case baseCommitSHA = "base_commit_sha"
        case startCommitSHA = "start_commit_sha"
        case createdAt = "created_at"
        case mergeRequestID = "merge_request_id"
        case state
        case realSize = "real_size"
        case patchIDSHA = "patch_id_sha"
        case commits
        case diffs
    }
}

// MARK: - Diff

public struct Diff: Decodable, Sendable {
    public let oldPath, newPath, aMode, bMode: String
    public let diff: String
    public let newFile, renamedFile, deletedFile, generatedFile: Bool

    enum CodingKeys: String, CodingKey {
        case oldPath = "old_path"
        case newPath = "new_path"
        case aMode = "a_mode"
        case bMode = "b_mode"
        case diff
        case newFile = "new_file"
        case renamedFile = "renamed_file"
        case deletedFile = "deleted_file"
        case generatedFile = "generated_file"
    }
}
