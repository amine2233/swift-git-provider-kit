import Foundation

/// Creates a new label for the given repository with the given name and color.
public struct LabelRequest: Codable, Sendable {
    /// The name of the label
    public let name: String
    /// The color of the label given in 6-digit hex notation with leading ‘#’ sign (for example, #FFAABB) or
    /// one of the CSS color names
    public let color: String
    /// The description of the label
    public let description: String?
    /// The priority of the label. Must be greater or equal than zero or null to remove the priority.
    public let priority: Int?

    enum CodingKeys: String, CodingKey {
        case name
        case color
        case description
        case priority
    }

    public init(name: String, color: String, description: String?, priority: Int?) {
        self.name = name
        self.color = color
        self.description = description
        self.priority = priority
    }
}

/// Update a label for the given repository with the given name and color.
public struct UpdateLabelRequest: Codable, Sendable {
    /// The name of the label
    public let name: String
    /// The color of the label given in 6-digit hex notation with leading ‘#’ sign (for example, #FFAABB) or
    /// one of the CSS color names
    public let color: String
    /// The description of the label
    public let description: String?
    /// The priority of the label. Must be greater or equal than zero or null to remove the priority.
    public let priority: Int?

    enum CodingKeys: String, CodingKey {
        case name = "new_name"
        case color
        case description
        case priority
    }

    public init(name: String, color: String, description: String?, priority: Int?) {
        self.name = name
        self.color = color
        self.description = description
        self.priority = priority
    }
}
