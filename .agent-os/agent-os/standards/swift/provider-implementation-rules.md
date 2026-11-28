---
description: How provider-specific repository implementations handle requests and responses
---

# Provider Implementation Rules

Each provider uses the response handling pattern natural to its underlying client. Do not force uniformity.

## GitLab (NetworkProvider + Response Chain)

```swift
let response = try await networkProvider.request(
    request: RequestFactory.create(path: "projects/:id/labels", ...),
    modifier: requestModifier
)
return try response
    .validateToken(using: jsonDecoder)
    .validate()
    .decode(Label.self, using: jsonDecoder)
```

- Uses `NetworkProvider` for raw HTTP
- Response chain: `.validateToken()` → `.validate()` → `.decode(T.self)` or `.pagination(T.self)`
- Auth errors (401/403) handled by `.validateToken()` throwing `GitlabNetworkError`
- Pagination extracted from HTTP headers (`x-total`, `x-page`, etc.)

## GitHub (Generated OpenAPI Client)

```swift
let response = try await client.issuesListLabelsForRepo(input)
switch response {
case .ok(let okResponse):
    // Map to shared model
case .notFound:
    throw GitProviderNetworkError(code: .notFound, ...)
case .undocumented:
    throw GitProviderNetworkError(code: .undocumented, ...)
}
```

- Uses generated `Client` from `swift-github-open-api`
- Switch on discriminated union responses
- Map generated types to shared `GitProviderModel` types
- Error codes extend `GitProviderNetworkErrorCode` via static properties

## Shared Rules

- All implementations return `GitProviderModel` types — never expose provider-specific types
- All errors map to `GitProviderNetworkError` or provider-specific error enums
- `@preconcurrency import` for dependencies not yet Sendable-annotated
