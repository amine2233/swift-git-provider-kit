import Foundation

/// The visibility of a project.
public enum GitProjectVisibility: String, Decodable, Sendable {
    /// Visible to everyone.
    case `public`
    /// Visible to every signed-in user of the instance.
    case `internal`
    /// Visible to its members.
    case `private`
}

/// A project (GitLab) or a repository (GitHub).
public struct GitProject: Decodable, Sendable, Hashable {
    /// The provider identifier. GitLab repositories are bound to it.
    public let id: Int
    /// The display name.
    public let name: String
    /// The last component of the path: the `repo` GitHub repositories are bound to.
    public let path: String
    /// The path of the owner or of the group: the `owner` GitHub repositories are bound to.
    public let namespace: String
    /// The whole path, for example `group/subgroup/project` or `owner/repo`.
    public let fullPath: String
    /// The description.
    public let description: String?
    /// The default branch; `nil` for an empty repository.
    public let defaultBranch: String?
    /// The URL of the project page.
    public let webURL: String
    /// Who can see the project.
    public let visibility: GitProjectVisibility
    /// Whether the project is archived, hence read only.
    public let isArchived: Bool
    /// The number of open issues. Always `nil` on GitHub, whose count includes pull requests.
    public let openIssuesCount: Int?
    /// The creation date, in ISO 8601.
    public let createdAt: String?
    /// The date of the last activity, in ISO 8601.
    public let updatedAt: String?

    /// Creates a project.
    public init(
        id: Int,
        name: String,
        path: String,
        namespace: String,
        fullPath: String,
        description: String?,
        defaultBranch: String?,
        webURL: String,
        visibility: GitProjectVisibility,
        isArchived: Bool,
        openIssuesCount: Int?,
        createdAt: String?,
        updatedAt: String?
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.namespace = namespace
        self.fullPath = fullPath
        self.description = description
        self.defaultBranch = defaultBranch
        self.webURL = webURL
        self.visibility = visibility
        self.isArchived = isArchived
        self.openIssuesCount = openIssuesCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
