import Foundation

public struct TagRequest: Codable, Sendable {
    public let tagName: String
    public let ref: String
    public let message: String?

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case ref
        case message
    }

    public init(tagName: String, ref: String, message: String?) {
        self.tagName = tagName
        self.ref = ref
        self.message = message
    }
}
