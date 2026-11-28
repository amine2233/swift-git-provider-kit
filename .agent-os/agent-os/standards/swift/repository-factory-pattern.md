---
description: Factory-protocol-implementation pattern for repository types
---

# Repository Factory Pattern

Every repository follows: **protocol** → **factory enum** → **private struct implementation**.

## Structure

```swift
// 1. Protocol in GitProviderNetwork module
public protocol LabelsRepository: Sendable {
    func labels(...) async throws -> Pagination<Label>
}

// 2. Empty enum factory (declared alongside protocol)
public enum LabelsRepositoryFactory {}

// 3. Factory extension in provider module (e.g. GitProviderNetworkGitlab)
extension LabelsRepositoryFactory {
    public static func makeGitlab(...) -> LabelsRepository {
        LabelsRepositoryDefault(...)
    }
}

// 4. Private implementation in same file as factory extension
private struct LabelsRepositoryDefault: LabelsRepository { ... }
```

## Rules

- Factory is always an `enum` (no instances, pure namespace)
- Implementations are `private struct` — consumers depend on the protocol only
- Exception: `internal` visibility is acceptable when test targets need direct access
- Implementation naming: `{Protocol}Default` for GitLab, `{Protocol}{Provider}` for others (e.g. `LabelsRepositoryGithub`)
- Factory return type is always the protocol, never the concrete struct
- One file per repository per provider module
