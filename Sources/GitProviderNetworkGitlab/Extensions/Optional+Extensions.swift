import Foundation

extension Optional {
    func map<Output>(_ transform: (Wrapped) throws -> Output?) rethrows -> Output? {
        guard let wrapped = self else { return nil }

        return try transform(wrapped)
    }

    func map<Output>(default: Output, transform: (Wrapped) throws -> Output?) rethrows -> Output {
        guard let wrapped = self else { return `default` }

        return try transform(wrapped) ?? `default`
    }

    /// Return the value of the Optional or the `default` parameter
    /// - param: The value to return if the optional is empty
    public func or(_ default: Wrapped) -> Wrapped {
        self ?? `default`
    }
}
