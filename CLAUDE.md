# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

A Swift 6.0 package providing a multi-provider Git API abstraction (GitLab v4 + GitHub). Four modules with clear separation: shared models, provider-agnostic protocols, and provider-specific implementations.

## Build & Test Commands

```bash
swift build                          # Quick local build
swift test                           # Quick local tests
mise run test                        # Tests (same task CI runs on macOS + Linux)
mise run test-coverage               # Tests with coverage report
mise run test-ios                    # Tests on an iPhone simulator
mise run build-platforms             # Build for iOS, tvOS, watchOS, visionOS, macOS
mise run format                      # Format code (assay)
mise run check_format                # Format + fail if diff
mise run lint                        # check_code + check_documentation (assay)
mise run build_documentations        # DocC into ./public
mise run release --dry-run           # Preview semantic-release
```

Toolchain: `mise.toml` pins `executor` (build, docs, release) and `assay` (format, lint). CI is GitHub Actions
(`.github/workflows/`), reusing `amine2233/ci-shared`, which only calls these mise tasks.

## Architecture

```
GitProviderModel          — Shared domain models (Label, Project, Pagination<T>, request types)
GitProviderNetwork        — Provider-agnostic protocols (LabelsRepository, etc.) + query parameter types
GitProviderNetworkGitlab  — GitLab implementations using NetworkingMiddle (NetworkProvider)
GitProviderNetworkGithub  — GitHub implementations using generated OpenAPI client (swift-github-open-api)
```

**Repository factory pattern**: Public enums with static methods return private struct implementations (e.g., `LabelsRepositoryFactory.makeGitlab()` → `LabelsRepositoryDefault`).

**GitLab API call chain**: `networkProvider.request(...)` → `.validateToken()` → `.validate()` → `.decode(T.self)`. Authentication via `RequestModifier` (bearer token). Pagination extracted from HTTP headers (`x-total`, `x-page`, etc.).

**GitHub API call chain**: Uses generated `GitHubClient` with typed response discriminated unions (`switch` on `.ok`, `.created`, `.notFound`, etc.), mapped to shared `GitProviderModel` types.

## Testing

Tests use **MockingBird** (from `NetworkingMiddleMocking`) — HTTP recording/playback at the `URLProtocol` level. Pre-recorded JSON responses live in `Tests/*/Resources/`. The `bundle.json` file maps request URLs to response files.

To add a new test: add a JSON response file in the appropriate `Resources/` subfolder, register it in `bundle.json`, and reference it via `Bundle.module.resourcePath`.

## Key Dependencies

- **NetworkingMiddle**: HTTP abstraction (Request, Response, NetworkProvider, RequestModifier)
- **NetworkingMiddleOpenApiRuntime**: Bridges NetworkProvider to OpenAPI transport (GitHub only)
- **swift-github-open-api**: Generated GitHub API client
