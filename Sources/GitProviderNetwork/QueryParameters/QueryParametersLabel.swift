//
//  QueryParametersRelease.swift
//  gitlab-network
//
//  Created by Amine BENSALAH on 17/05/2025.
//
import Foundation

public struct QueryParametersLabel: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case withCounts = "with_counts"
        case includeAncestorGroups = "include_ancestor_groups"
        case search
        case page
        case perPage = "per_page"
    }

    /// Whether or not to include issue and merge request counts. Defaults to false.
    public let withCounts: Bool?
    /// Include ancestor groups. Defaults to true.
    public let includeAncestorGroups: Bool?
    /// Keyword to filter labels by.
    public let search: String?
    /// Page number (default: 1).
    public let page: Int?
    /// Number of items to list per page (max: 100).
    public let perPage: Int?

    public init(
        withCounts: Bool? = nil,
        includeAncestorGroups: Bool? = nil,
        search: String? = nil,
        page: Int? = nil,
        perPage: Int? = nil
    ) {
        self.withCounts = withCounts
        self.includeAncestorGroups = includeAncestorGroups
        self.search = search
        self.page = page
        self.perPage = perPage
    }
}
