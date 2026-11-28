import Foundation

// MARK: Lint

// MARK: - Welcome

public struct CILint: Codable, Sendable {
    public let valid: Bool
    public let errors, warnings: [String]
    public let mergedYAML: String?

    enum CodingKeys: String, CodingKey {
        case valid
        case errors
        case warnings
        case mergedYAML = "merged_yaml"
    }

    public init(
        valid: Bool,
        errors: [String],
        warnings: [String],
        mergedYAML: String?
    ) {
        self.valid = valid
        self.errors = errors
        self.warnings = warnings
        self.mergedYAML = mergedYAML
    }
}

/// The pagination
public struct Pagination<T: Decodable & Sendable>: Decodable, Sendable {
    /// The data
    public let data: [T]
    /// The total number of items.
    public let xTotal: Int?
    /// The total number of pages.
    public let xTotalPages: Int?
    /// The index of the previous page.
    public let xPrevPage: Int?
    /// The number of items per page.
    public let xPerPage: Int?
    /// The index of the current page (starting at 1).
    public let xPage: Int?
    /// The index of the next page.
    public let xNextPage: Int?

    public init(
        data: [T],
        xTotal: Int?,
        xTotalPages: Int?,
        xPrevPage: Int?,
        xPerPage: Int?,
        xPage: Int?,
        xNextPage: Int?
    ) {
        self.data = data
        self.xTotal = xTotal
        self.xTotalPages = xTotalPages
        self.xPrevPage = xPrevPage
        self.xPerPage = xPerPage
        self.xPage = xPage
        self.xNextPage = xNextPage
    }
}

// MARK: - Groups

// MARK: - WelcomeElement

public struct Groups: Decodable, Sendable {
    public let id: Int
    public let name, path, description, visibility: String
    public let shareWithGroupLock, requireTwoFactorAuthentication: Bool
    public let twoFactorGracePeriod: Int
    public let projectCreationLevel: String
    public let autoDevopsEnabled: Bool?
    public let subgroupCreationLevel: String
    public let emailsDisabled, emailsEnabled, mentionsDisabled: Bool?
    public let lfsEnabled: Bool
    public let defaultBranch: String?
    public let defaultBranchProtection: Int
    /// The default_branch_protection_defaults attribute describes the default branch protection defaults. All
    /// parameters are optional.
    public let defaultBranchProtectionDefaults: DefaultBranchProtectionDefaults
    public let avatarURL: String?
    public let webURL: String
    public let requestAccessEnabled: Bool
    public let repositoryStorage: String?
    public let fullName: String
    public let fullPath: String?
    public let fileTemplateProjectID: Int?
    public let parentID: Int?
    public let createdAt: String
    public let ipRestrictionRanges: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case path
        case description
        case visibility
        case shareWithGroupLock = "share_with_group_lock"
        case requireTwoFactorAuthentication = "require_two_factor_authentication"
        case twoFactorGracePeriod = "two_factor_grace_period"
        case projectCreationLevel = "project_creation_level"
        case autoDevopsEnabled = "auto_devops_enabled"
        case subgroupCreationLevel = "subgroup_creation_level"
        case emailsDisabled = "emails_disabled"
        case emailsEnabled = "emails_enabled"
        case mentionsDisabled = "mentions_disabled"
        case lfsEnabled = "lfs_enabled"
        case defaultBranch = "default_branch"
        case defaultBranchProtection = "default_branch_protection"
        case defaultBranchProtectionDefaults = "default_branch_protection_defaults"
        case avatarURL = "avatar_url"
        case webURL = "web_url"
        case requestAccessEnabled = "request_access_enabled"
        case repositoryStorage = "repository_storage"
        case fullName = "full_name"
        case fullPath = "full_path"
        case fileTemplateProjectID = "file_template_project_id"
        case parentID = "parent_id"
        case createdAt = "created_at"
        case ipRestrictionRanges = "ip_restriction_ranges"
    }
}

// MARK: - DefaultBranchProtectionDefaults

/// The default_branch_protection_defaults attribute describes the default branch protection defaults. All
/// parameters are optional.
public struct DefaultBranchProtectionDefaults: Decodable, Sendable {
    /// An array of access levels allowed to push. Supports Developer (30) or Maintainer (40).
    public let allowedToPush: [AllowedTo]
    /// Allow force push for all users with push access.
    public let allowForcePush: Bool
    /// An array of access levels allowed to merge. Supports Developer (30) or Maintainer (40).
    public let allowedToMerge: [AllowedTo]
    /// Allow developers to initial push.
    public let developerCanInitialPush: Bool?

    enum CodingKeys: String, CodingKey {
        case allowedToPush = "allowed_to_push"
        case allowForcePush = "allow_force_push"
        case allowedToMerge = "allowed_to_merge"
        case developerCanInitialPush = "developer_can_initial_push"
    }
}

// MARK: - AllowedTo

public struct AllowedTo: Decodable, Sendable {
    public let accessLevel: Int

    enum CodingKeys: String, CodingKey {
        case accessLevel = "access_level"
    }
}

public struct ErrorResponse: Decodable, Sendable {
    public let error: String
    public let errorDescription: String?

    enum CodingKeys: String, CodingKey {
        case error
        case errorDescription = "error_description"
    }
}

public struct UnauthorizedResponse: Decodable, Sendable {
    public let message: String
}

// MARK: Release_Link

public struct ReleaseLinkResponse: Decodable, Sendable {
    public enum LinkType: String, Decodable, Sendable {
        case other
        case runbook
        case image
        case package
    }

    public let id: Int
    public let name: String
    public let url: String
    public let directAssetPath: String?
    public let linkType: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case url
        case directAssetPath = "direct_asset_path"
        case linkType = "link_type"
    }
}
