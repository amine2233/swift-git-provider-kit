import Foundation

public struct LintRequest: Codable, Sendable {
    public let content: String

    enum CodingKeys: String, CodingKey {
        case content
    }

    public init(content: String) {
        self.content = content
    }
}
