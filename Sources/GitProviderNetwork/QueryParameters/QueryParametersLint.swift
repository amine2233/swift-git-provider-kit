import Foundation

public struct QueryParametersLint: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case includeMergedYaml = "include_merged_yaml"
    }

    /// Include merged yaml. default is false
    public let includeMergedYaml: Bool?

    public init(includeMergedYaml: Bool? = nil) {
        self.includeMergedYaml = includeMergedYaml
    }
}
