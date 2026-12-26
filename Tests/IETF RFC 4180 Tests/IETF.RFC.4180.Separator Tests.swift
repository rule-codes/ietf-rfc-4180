import ASCII
import IETF_RFC_4180
import Testing

@Suite struct `IETF.RFC.4180.Separator Tests` {
    @Test
    func `a separator is any ASCII character but a quote or a line break`() {
        #expect(IETF.RFC.`4180`.Separator(.comma) == .comma)
        #expect(IETF.RFC.`4180`.Separator(.semicolon) == .semicolon)
        #expect(IETF.RFC.`4180`.Separator(.htab) == .tab)
        #expect(IETF.RFC.`4180`.Separator(.quotationMark) == nil)
        #expect(IETF.RFC.`4180`.Separator(.cr) == nil)
        #expect(IETF.RFC.`4180`.Separator(.lf) == nil)
    }

    @Test
    func `the chosen separator parts fields and the others are text`() throws(IETF.RFC.`4180`.Error) {
        let text = "a;b,c\td"
        let fields = [
            IETF.RFC.`4180`.Separator.comma: ["a;b", "c\td"],
            .semicolon: ["a", "b,c\td"],
            .tab: ["a;b,c", "d"],
        ]
        for (separator, expected) in fields {
            let document = try IETF.RFC.`4180`.Document(text, format: IETF.RFC.`4180`.Format(separator: separator, strictness: .lenient))
            #expect(document.records.map(\.fields) == [expected])
        }
    }
}
