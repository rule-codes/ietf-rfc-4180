public import Text

extension IETF.RFC.`4180` {
    public struct Error: Swift.Error, Hashable {
        public let reason: Reason

        public let location: Text.Location

        public init(_ reason: Reason, at location: Text.Location) {
            self.reason = reason
            self.location = location
        }
    }
}

extension IETF.RFC.`4180`.Error: CustomStringConvertible {
    public var description: String { "\(location): \(reason)" }
}
