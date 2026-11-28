//
//  QueryParametersRelease.swift
//  gitlab-network
//
//  Created by Amine BENSALAH on 17/05/2025.
//
import Foundation

public struct QueryParametersRelease: Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case sort
        case orderBy = "order_by"
        case includeHtmlDescription = "include_html_description"
        case perPage = "per_page"
        case page
    }

    /// The field to use as order. Either `released_at` (default) or `created_at`.
    public let orderBy: String?
    /// The direction of the order. Either `desc` (default) for descending order or `asc` for ascending order.
    public let sort: String?
    /// If `true`, a response includes HTML rendered Markdown of the release description.
    public let includeHtmlDescription: Bool?
    public let perPage: Int?
    public let page: Int?

    public init(
        orderBy: String? = nil,
        sort: String? = nil,
        includeHtmlDescription: Bool? = nil,
        perPage: Int? = nil,
        page: Int? = nil
    ) {
        self.orderBy = orderBy
        self.sort = sort
        self.includeHtmlDescription = includeHtmlDescription
        self.perPage = perPage
        self.page = page
    }
}
