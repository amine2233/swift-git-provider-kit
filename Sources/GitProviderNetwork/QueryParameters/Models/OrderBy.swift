import Foundation

/// The `order_by` query parameter
public enum OrderBy: String, Encodable, Sendable {
    case id
    case name
    case path
    case createdAt = "created_at"
    case updatedAt = "updated_at"
    case starCount = "star_count"
    case lastActivityAt = "last_activity_at"
    case similarity
    case repositorySize = "repository_size"
    case storageSize = "storage_size"
    case packagesSize = "packages_size"
    case wikiSize = "wiki_size"
}
