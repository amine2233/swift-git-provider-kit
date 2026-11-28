---
description: Required shape for all repository protocol definitions
---

# Repository Protocol Shape

All repository protocols follow this structure.

## Required Conformances

```swift
public protocol LabelsRepository: Sendable {
    func labels(queryParameters: QueryParametersLabel?) async throws -> Pagination<Label>
    func create(requestBody: LabelRequest?) async throws -> Label
    func delete(labelId: String) async throws
}
```

## Rules

- Always conform to `Sendable`
- Every method is `async throws` — no exceptions
- Return shared `GitProviderModel` types, never provider-specific types
- Query parameters: optional struct (`QueryParameters{Entity}?`) — callers pass `nil` to use defaults
- Request bodies: optional struct (`{Entity}Request?`)
- IDs are `String` (even if the underlying API uses integers)
- Paginated lists return `Pagination<T>`, single items return `T` directly

## Protocol Location

- Defined in `GitProviderNetwork` module
- Factory enum declared in the same file as the protocol
- Implementations live in provider modules (`GitProviderNetworkGitlab`, `GitProviderNetworkGithub`)
