public import ASCII

extension IETF.RFC.`4180` {
    public struct Separator: Sendable, Hashable {
        public let code: ASCII.Code

        public init?(_ code: ASCII.Code) {
            guard ![ASCII.Code.quotationMark, .cr, .lf].contains(code) else { return nil }
            self.code = code
        }

        init(unchecked code: ASCII.Code) {
            self.code = code
        }
    }
}

extension IETF.RFC.`4180`.Separator {
    public static let comma = Self(unchecked: .comma)

    public static let semicolon = Self(unchecked: .semicolon)

    public static let tab = Self(unchecked: .htab)
}
