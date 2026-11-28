import Foundation
import GitProviderModel
import GitProviderNetwork
import NetworkingMiddle

extension Response {
    /// validate token
    public func validateToken(using decoder: JSONDecoder) throws -> Self {
        if statusCode == 401 {
            do {
                let model = try decodeError(UnauthorizedResponse.self, using: decoder)
                throw GitProviderNetworkError.unauthorized(message: model.message)
            } catch {
                throw GitProviderNetworkError.decodeErrorResponse
            }
        }
        if statusCode == 403 {
            do {
                let model = try decodeError(ErrorResponse.self, using: decoder)
                throw GitProviderNetworkError.invalidToken(
                    error: model.error,
                    errorDescription: model.errorDescription
                )
            } catch {
                throw GitProviderNetworkError.decodeErrorResponse
            }
        }
        return self
    }
}
