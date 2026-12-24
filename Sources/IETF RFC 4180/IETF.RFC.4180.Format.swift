public import ASCII
import Product_Macro

extension IETF.RFC.`4180` {
    @Memberwise
    public struct Format: Sendable, Hashable {
        public var header: IETF.RFC.`4180`.Header = .absent

        public var separator: IETF.RFC.`4180`.Separator = .comma

        public var strictness: IETF.RFC.`4180`.Strictness = .strict

        public var quoting: IETF.RFC.`4180`.Quoting = .needed

        public var ending: ASCII.Line.Ending = .crlf

        public var termination: IETF.RFC.`4180`.Termination = .terminated
    }
}
