# EnvironmentVariables — Shaping Notes

## Scope

Add a provider-agnostic `EnvironmentVariables` protocol that abstracts CI/CD environment variable access. Each provider (GitHub, GitLab) maps unified property names (like `baseRef`) to the correct environment variable keys. A `ProcessInfoProvider` protocol wraps `ProcessInfo` for testability.

## Decisions

- Protocol named `ProcessInfoProvider` (not `ProcessProtocol` as in the original plan) — follows naming rule of no `Protocol` suffix
- `EnvironmentVariables` protocol exposes both typed properties (`baseRef`) and a generic `subscript(key:)` for raw access
- The `subscribe(key:)` in the original plan was clarified to be a `subscript`, not a function
- Factory pattern applies despite no network calls — simpler parameters (just `processInfoProvider`)
- Provider-specific env var extensions deferred until concrete use cases arise
- Structs stay `private` for now — can be changed to `internal` when provider-specific extensions are needed
- No visuals — CLI-only feature, no UI component
- This is a Phase 2 (Post-Launch) feature per the product roadmap

## Context

- **Visuals:** None — CLI feature
- **References:** Existing repository factory pattern (LabelsRepository, ReleasesRepository)
- **Product alignment:** Phase 2 post-launch feature per roadmap

## Standards Applied

- **repository-factory-pattern** — Protocol + factory enum + private struct pattern
- **repository-protocol-shape** — Sendable conformance, protocol structure rules
- **provider-implementation-rules** — Provider-specific handling (simplified: no network calls)
- **factory-method-naming** — `makeGitlab()` / `makeGithub()` naming
