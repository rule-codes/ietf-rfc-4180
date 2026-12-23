public import ASCII

extension IETF.RFC.`4180` {
    public struct Format: Sendable, Hashable {
        public var header: IETF.RFC.`4180`.Header

        public var separator: IETF.RFC.`4180`.Separator

        public var strictness: IETF.RFC.`4180`.Strictness

        public var quoting: IETF.RFC.`4180`.Quoting

        public var ending: ASCII.Line.Ending

        public var termination: IETF.RFC.`4180`.Termination

        public init(
            header: IETF.RFC.`4180`.Header = .absent,
            separator: IETF.RFC.`4180`.Separator = .comma,
            strictness: IETF.RFC.`4180`.Strictness = .strict,
            quoting: IETF.RFC.`4180`.Quoting = .needed,
            ending: ASCII.Line.Ending = .crlf,
            termination: IETF.RFC.`4180`.Termination = .terminated
        ) {
            self.header = header
            self.separator = separator
            self.strictness = strictness
            self.quoting = quoting
            self.ending = ending
            self.termination = termination
        }
    }
}
