import Foundation

/// Top-level factory for provider-agnostic network components.
public enum GitProviderNetworkFactory {
    /// Factory methods for creating use cases.
    public enum UseCases {
        /// Creates a ``SemanticVersionUseCase`` instance.
        public static func semanticVersionUseCase() -> any SemanticVersionUseCase {
            SemanticVersionUseCaseDefault()
        }
    }
}
