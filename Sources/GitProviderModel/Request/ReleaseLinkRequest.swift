import Foundation

public struct ReleaseLinkRequest: Encodable, Sendable {
    public enum LinkType: String, Encodable, Sendable {
        case other
        case runbook
        case image
        case package
    }

    enum CodingKeys: String, CodingKey {
        case name
        case tagName = "tag_name"
        case url
        case directAssetPath = "direct_asset_path"
        case linkType = "link_type"
    }

    /// The name of the link. Link names must be unique in the release.
    public let name: String
    /// The tag associated with the Release.
    public let tagName: String
    /// The URL of the link. Link URLs must be unique in the release.
    public let url: String
    /// Optional path for a direct asset link.
    public let directAssetPath: String?
    /// The type of the link: other, runbook, image, package. Defaults to other.
    public let linkType: LinkType

    init(
        name: String,
        tagName: String,
        url: String,
        directAssetPath: String?,
        linkType: LinkType = .other
    ) {
        self.name = name
        self.tagName = tagName
        self.url = url
        self.directAssetPath = directAssetPath
        self.linkType = linkType
    }

    /// Creates a new `QueryParametersRelease` instance for creating a release.
    ///
    /// - Parameters:
    ///   - name: The name of the link. Link names must be unique in the release.
    ///   - tagName: The tag associated with the Release.
    ///   - url: The URL of the link. Link URLs must be unique in the release..
    ///   - directAssetPath: Optional path for a direct asset link.
    ///   - linkType: The type of the link: other, runbook, image, package. Defaults to other.
    /// - Returns: A configured `ReleaseRequest` object.
    public static func create(
        name: String,
        tagName: String,
        url: String,
        directAssetPath: String?,
        linkType: LinkType = .other
    ) -> ReleaseLinkRequest {
        ReleaseLinkRequest(
            name: name,
            tagName: tagName,
            url: url,
            directAssetPath: directAssetPath,
            linkType: linkType
        )
    }
}
