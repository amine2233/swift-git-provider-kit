import Foundation

public struct QueryParametersPipelines: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case name
        case orderBy = "order_by"
        case sort
        case ref
        case scope
        case status
        case yamlErrors = "yaml_errors"
        case page
        case perPage = "per_page"
    }

    /// Return pipelines with the specified name.
    public let name: String?
    /// Return projects ordered
    public let orderBy: OrderBy?
    /// Return projects sorted in asc or desc order. Default is desc.
    public let sort: Sort?
    /// The ref of pipelines
    public let ref: String?
    /// The scope of pipelines, one of: running, pending, finished, branches, tags
    public let scope: Scope?
    /// The status of pipelines, one of: created, waiting_for_resource, preparing, pending, running, success,
    /// failed, canceled, skipped, manual, scheduled
    public let status: Status?
    /// Page number (default: 1).
    public let page: Int?
    /// Number of items to list per page (default: 20, max: 100).
    public let perPage: Int?
    /// Returns pipelines with invalid configurations
    public let yamlErrors: Bool?

    public init(
        name: String? = nil,
        orderBy: OrderBy? = nil,
        sort: Sort? = nil,
        ref: String? = nil,
        scope: Scope? = nil,
        status: Status? = nil,
        page: Int? = nil,
        perPage: Int? = nil,
        yamlErrors: Bool? = nil
    ) {
        self.name = name
        self.orderBy = orderBy
        self.sort = sort
        self.ref = ref
        self.scope = scope
        self.status = status
        self.page = page
        self.perPage = perPage
        self.yamlErrors = yamlErrors
    }
}

public enum Scope: String, Encodable, Sendable {
    case running
    case pending
    case finished
    case branches
    case tags
}

public enum Status: String, Encodable, Sendable {
    case created
    case preparing
    case pending
    case running
    case success
    case failed
    case canceled
    case skipped
    case manual
    case scheduled
    case waitingForResource = "waiting_for_resource"
}
