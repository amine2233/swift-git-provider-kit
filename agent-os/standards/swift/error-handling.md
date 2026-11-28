---
description: Single error type plus extensible error-code struct used across all modules
---

# Error Handling

One error type for the whole package: `GitProviderNetworkError`
(struct conforming to `Error`, `CustomStringConvertible`, `Sendable`, `Hashable`)
carrying `code` + `message`. Never define a second error struct or enum.

## Error codes are extensible structs, not enums

`GitProviderNetworkErrorCode` is a `RawRepresentable` struct. Each module adds
its own codes via extension — there is no central enum to edit:

```swift
extension GitProviderNetworkErrorCode {
    static let notFound = Self(rawValue: "not_found")
    static let undocumented = Self(rawValue: "undocumented")
}
```

- `rawValue` is snake_case (house style for readability/grep; not matched against API responses)
- A struct lets any provider module extend the codes AND wrap raw API strings
- Use `Self(rawValue:)`, not the long type name

## Construct via static members for shared cases

```swift
extension GitProviderNetworkError {
    public static func unauthorized(message: String?) -> Self {
        .init(code: .unauthorized, message: message ?? "")
    }
    public static let decodeErrorResponse = Self(code: .decodeErrorResponse, message: "Decode error response")
}

throw .unauthorized(message: model.message)
```

- One-off codes: `throw GitProviderNetworkError(code: .notFound, message: "...")`
- Always provide a human-readable `message`; `description` renders `"code: message"`
- Map every provider failure (GitLab 401/403, GitHub `.undocumented` / `.notFound` / `.unprocessableContent`) to this type — never leak provider-specific error types
