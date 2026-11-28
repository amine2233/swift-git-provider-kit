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
    }

    /// Whether or not to include issue and merge request counts. Defaults to false.
    public let withCounts: Bool?
    /// Include ancestor groups. Defaults to true.
    public let includeAncestorGroups: Bool?
    /// Keyword to filter labels by.
    public let search: String?

    public init(
        withCounts: Bool? = nil,
        includeAncestorGroups: Bool? = nil,
        search: String? = nil
    ) {
        self.withCounts = withCounts
        self.includeAncestorGroups = includeAncestorGroups
        self.search = search
    }
}
