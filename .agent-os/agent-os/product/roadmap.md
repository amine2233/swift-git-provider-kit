# Product Roadmap

## Phase 1: MVP

- Provider-agnostic protocols for core Git operations (Labels, Releases, Projects, MergeRequests)
- GitLab v4 implementation via NetworkingMiddle
- GitHub implementation via generated OpenAPI client
- Shared domain models (Label, Project, Pagination, request types)
- Repository factory pattern for clean instantiation

## Phase 2: Post-Launch

- Environment Variables abstraction: a protocol to read CI/CD environment variables (base ref, etc.) with provider-specific implementations for GitHub (`GITHUB_BASE_REF`) and GitLab (`CI_DEFAULT_BRANCH`)
- Provider-specific extensions for environment variables that don't have cross-provider equivalents
