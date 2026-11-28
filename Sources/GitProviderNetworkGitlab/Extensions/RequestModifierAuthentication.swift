import NetworkingMiddle

/// The GitlabRequest Modifier factory
public enum GitLabRequestModifierFactory {
    /// Create an authentication modifier to inject the access token
    ///
    /// - Parameter accessToken: The access token to be able to authenticate request.
    /// - Returns: The new RequestModifier
    public static func authentication(accessToken: String) -> any RequestModifier {
        RequestModifierAuthentication(accessToken: accessToken)
    }
}

/// The request modifier to authenticate a request
struct RequestModifierAuthentication: RequestModifier {
    let accessToken: String

    func modify(baseURL: String, request: inout Request) throws {
        request = request.authorised(bearer: accessToken)
    }
}
