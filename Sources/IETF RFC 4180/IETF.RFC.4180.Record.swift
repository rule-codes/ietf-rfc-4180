extension IETF.RFC.`4180` {
    public struct Record: Sendable, Hashable {
        public let fields: [String]

        public init?(_ fields: [String]) {
            guard !fields.isEmpty else { return nil }
            self.fields = fields
        }

        public init(_ first: String, _ rest: String...) {
            self.fields = [first] + rest
        }
    }
}
