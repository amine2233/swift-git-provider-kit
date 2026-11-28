import Foundation

// MARK: - Label

public struct Label: Decodable, Sendable {
    public let id: Int
    public let name, color, textColor: String
    public let description: String?
    public let descriptionHTML: String?
    public let openIssuesCount, closedIssuesCount, openMergeRequestsCount: Int?
    public let subscribed: Bool
    public let priority: Int?
    public let isProjectLabel: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case color
        case textColor = "text_color"
        case description
        case descriptionHTML = "description_html"
        case openIssuesCount = "open_issues_count"
        case closedIssuesCount = "closed_issues_count"
        case openMergeRequestsCount = "open_merge_requests_count"
        case subscribed, priority
        case isProjectLabel = "is_project_label"
    }

    public init(
        id: Int,
        name: String,
        color: String,
        textColor: String,
        description: String?,
        descriptionHTML: String?,
        openIssuesCount: Int?,
        closedIssuesCount: Int?,
        openMergeRequestsCount: Int?,
        subscribed: Bool,
        priority: Int?,
        isProjectLabel: Bool
    ) {
        self.id = id
        self.name = name
        self.color = color
        self.textColor = textColor
        self.description = description
        self.descriptionHTML = descriptionHTML
        self.openIssuesCount = openIssuesCount
        self.closedIssuesCount = closedIssuesCount
        self.openMergeRequestsCount = openMergeRequestsCount
        self.subscribed = subscribed
        self.priority = priority
        self.isProjectLabel = isProjectLabel
    }
}
