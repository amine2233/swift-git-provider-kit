# Product Mission

## Problem

Teams and tools that interact with Git hosting platforms (GitLab, GitHub) are forced to write provider-specific code, creating tight coupling and duplication. Switching or supporting multiple providers requires rewriting API integrations from scratch.

## Target Users

DevOps and CI teams running pipelines and tooling across multiple Git providers who need a single, consistent interface regardless of the underlying platform.

## Solution

A protocol-driven Swift package that abstracts Git provider APIs behind shared protocols. Consuming code depends on provider-agnostic interfaces, making it trivial to swap or add Git providers without changing business logic. Each provider is a separate module with its own implementation details hidden behind the shared contract.
