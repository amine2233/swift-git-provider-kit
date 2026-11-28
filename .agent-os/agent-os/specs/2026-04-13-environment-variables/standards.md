# Standards for EnvironmentVariables

The following standards apply to this work.

---

## repository-factory-pattern

Every repository follows: **protocol** -> **factory enum** -> **private struct implementation**.

### Structure

```swift
// 1. Protocol in GitProviderNetwork module
public protocol LabelsRepository: Sendable { ... }

// 2. Empty enum factory (declared alongside protocol)
public enum LabelsRepositoryFactory {}

// 3. Factory extension in provider module
extension LabelsRepositoryFactory {
    public static func makeGitlab(...) -> LabelsRepository { ... }
}

// 4. Private implementation in same file as factory extension
private struct LabelsRepositoryDefault: LabelsRepository { ... }
```

### Rules

- Factory is always an `enum` (no instances, pure namespace)
- Implementations are `private struct`
- Implementation naming: `{Protocol}Default` for GitLab, `{Protocol}{Provider}` for others
- Factory return type is always the protocol, never the concrete struct
- One file per repository per provider module

---

## repository-protocol-shape

### Rules

- Always conform to `Sendable`
- Return shared `GitProviderModel` types, never provider-specific types
- Protocol defined in `GitProviderNetwork` module
- Factory enum declared in the same file as the protocol

---

## provider-implementation-rules

Each provider uses the response handling pattern natural to its underlying client.

### Shared Rules

- All implementations return `GitProviderModel` types
- All errors map to `GitProviderNetworkError` or provider-specific error enums

---

## factory-method-naming

Always use `make{Provider}()` — even if only one provider exists today.

### Method Names

```swift
LabelsRepositoryFactory.makeGitlab(...)
LabelsRepositoryFactory.makeGithub(...)
```
