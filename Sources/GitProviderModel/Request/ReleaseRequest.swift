import Foundation

public enum ReleaseRequestAssetLinkType: String, Sendable, Encodable {
    case other
    case runbook
    case image
    case package
}

public struct ReleaseRequestAssetLink: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case name
        case url
        case directAssetPath = "direct_asset_path"
        case linkType = "link_type"
    }

    /// The name of the link. Link names must be unique within the release.
    public let name: String
    /// The URL of the link. Link URLs must be unique within the release.
    public let url: String
    /// Optional path for a direct asset link.
    public let directAssetPath: String?
    /// The type of the link: other, runbook, image, package. Defaults to other.
    public let linkType: ReleaseRequestAssetLinkType?

    public init(
        name: String,
        url: String,
        directAssetPath: String?,
        linkType: ReleaseRequestAssetLinkType?
    ) {
        self.name = name
        self.url = url
        self.directAssetPath = directAssetPath
        self.linkType = linkType
    }
}

public struct ReleaseRequestAsset: Encodable, Sendable {
    /// An array of assets links.
    public let links: [ReleaseRequestAssetLink]?

    public init(links: [ReleaseRequestAssetLink]?) {
        self.links = links
    }
}

/// Tag-related information for a release request.
public struct ReleaseRequestTagInfo: Sendable {
    /// The tag where the release is created from.
    public let tagName: String
    /// Message to use if creating a new annotated tag.
    public let tagMessage: String?
    /// If a tag specified in `tagName` doesn't exist, the release is created from ref and tagged with
    /// `tagName`. It can be a commit SHA, another tag name, or a branch name.
    public let ref: String?

    public init(tagName: String, tagMessage: String? = nil, ref: String? = nil) {
        self.tagName = tagName
        self.tagMessage = tagMessage
        self.ref = ref
    }
}

public struct ReleaseRequest: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case name
        case tagName = "tag_name"
        case tagMessage = "tag_message"
        case description
        case ref
        case milestones
        case assets
        case releasedAt = "released_at"
    }

    /// The release name.
    public let name: String?
    /// The tag where the release is created from.
    public let tagName: String
    /// Message to use if creating a new annotated tag.
    public let tagMessage: String?
    /// The description of the release. You can use Markdown.
    public let description: String?
    /// If a `tag` specified in `tag_name` doesn't exist, the release is created from ref and tagged with
    /// `tag_name`. It can be a commit SHA, another tag name, or a branch name.
    public let ref: String?
    /// The title of each milestone the release is associated with. GitLab Premium customers can specify group
    /// milestones.
    public let milestones: [String]?
    /// An array of assets links.
    public let assets: [ReleaseRequestAsset]?
    /// Date and time for the release. Defaults to the current time. Expected in ISO 8601 format
    /// (2019-03-15T08:00:00Z). Only provide this field if creating an upcoming or historical release.
    public let releasedAt: Date?

    /// Creates a new `ReleaseRequest` instance for creating a release.
    ///
    /// - Parameters:
    ///   - name: The name of the release.
    ///   - tagInfo: Tag-related information (tag name, tag message, ref).
    ///   - description: A description of the release.
    ///   - milestones: A list of milestone titles to associate with the release.
    ///   - assets: A list of assets to attach to the release.
    /// - Returns: A configured `ReleaseRequest` object.
    public static func create(
        name: String?,
        tagInfo: ReleaseRequestTagInfo,
        description: String?,
        milestones: [String]?,
        assets: [ReleaseRequestAsset]?
    ) -> ReleaseRequest {
        ReleaseRequest(
            name: name,
            tagName: tagInfo.tagName,
            tagMessage: tagInfo.tagMessage,
            description: description,
            ref: tagInfo.ref,
            milestones: milestones,
            assets: assets,
            releasedAt: nil
        )
    }

    /// Creates a new `ReleaseRequest` instance for updating an existing release.
    ///
    /// - Parameters:
    ///   - name: The new name of the release, if updating.
    ///   - tagName: The new tag name of the release, if updating.
    ///   - description: The new description of the release, if updating.
    ///   - milestones: The updated list of milestone titles to associate with the release.
    ///   - releasedAt: The new release date.
    /// - Returns: A configured `ReleaseRequest` object for update operations.
    public static func update(
        name: String?,
        tagName: String,
        description: String?,
        milestones: [String]?,
        releasedAt: Date?
    ) -> ReleaseRequest {
        ReleaseRequest(
            name: name,
            tagName: tagName,
            tagMessage: nil,
            description: description,
            ref: nil,
            milestones: milestones,
            assets: nil,
            releasedAt: releasedAt
        )
    }
}
