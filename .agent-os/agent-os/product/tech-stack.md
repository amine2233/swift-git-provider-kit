# Tech Stack

## Language

- Swift 6.0 with strict concurrency
- iOS 18+ / macOS 15+

## Package Management

- Swift Package Manager (SPM)
- Tuist + XcodeGen for project generation
- mise for toolchain management (`executor`, `assay`)

## Core Dependencies

- **NetworkingMiddle** — HTTP abstraction layer (Request, Response, NetworkProvider, RequestModifier)
- **NetworkingMiddleOpenApiRuntime** — Bridges NetworkProvider to OpenAPI transport (GitHub)
- **swift-github-open-api** — Generated GitHub API client

## Testing

- Swift Testing framework (@Test, #expect)
- **MockingBird** (from NetworkingMiddleMocking) — HTTP recording/playback at URLProtocol level
- Pre-recorded JSON responses in Tests/*/Resources/

## CI/Build

- GitHub Actions (`.github/workflows/`) reusing `amine2233/ci-shared`
- `mise.toml` tasks for build, test, format, lint, documentation and release
