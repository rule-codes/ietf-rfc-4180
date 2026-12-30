import Byte
import IETF_RFC_4180
import Testing
import Text

@Suite struct `IETF.RFC.4180.Error Tests` {
    typealias Document = IETF.RFC.`4180`.Document
    typealias Format = IETF.RFC.`4180`.Format

    static func error(_ reason: IETF.RFC.`4180`.Error.Reason, _ line: Text.Line.Number, _ column: Text.Line.Column) -> IETF.RFC.`4180`.Error {
        IETF.RFC.`4180`.Error(reason, at: Text.Location(line: line, column: column))
    }

    static let refusals: [(String, IETF.RFC.`4180`.Error)] = [
        ("a,b\r\nc,d\"e", error(.quote, 2, 4)),
        ("a, \"b\"", error(.quote, 1, 4)),
        ("a\r\n\"b\r\nc", error(.unclosed, 2, 1)),
        ("\"a\nb\rc\r\nd\"e", error(.trailing, 4, 3)),
        ("a,b\r\nc,d\r\ne", error(.length(expected: 2, found: 1), 3, 1)),
        ("a,b\r\n\r\n", error(.length(expected: 2, found: 1), 2, 1)),
    ]

    @Test(.tags(.`rule non-escaped`), arguments: refusals)
    func `what breaks the form is refused with its line and column`(text: String, expected: IETF.RFC.`4180`.Error) {
        #expect(throws: expected) { try Document(text) }
    }

    @Test(.tags(.`rule file`, .`rule CRLF`, .`rule CR`, .`rule LF`), arguments: [("a\nb", error(.ending, 1, 2)), ("ab\rc", error(.ending, 1, 3)), ("a\r\nb\r", error(.ending, 2, 2))])
    func `a bare line break is refused when read strictly and ends a record when read leniently`(
        text: String,
        expected: IETF.RFC.`4180`.Error
    ) throws(IETF.RFC.`4180`.Error) {
        #expect(throws: expected) { try Document(text) }
        #expect(try Document(text, format: Format(strictness: .lenient)).records.count == 2)
    }

    @Test(
        .tags(.`rule TEXTDATA`),
        arguments: [
            ("a\tb", error(.control, 1, 2)),
            ("\0", error(.control, 1, 1)),
            ("a,b\r\nc,\u{1B}", error(.control, 2, 3)),
            ("a\r\n\"b\r\n\u{7F}\"", error(.control, 3, 1)),
            ("\"\t\"", error(.control, 1, 2)),
        ]
    )
    func `a control character is refused when read strictly and is text when read leniently`(
        text: String,
        expected: IETF.RFC.`4180`.Error
    ) throws(IETF.RFC.`4180`.Error) {
        #expect(throws: expected) { try Document(text) }
        let fields = try Document(text, format: Format(strictness: .lenient)).records.flatMap(\.fields)
        #expect(fields.joined().unicodeScalars.contains { $0.value < 0x20 && $0 != "\r" && $0 != "\n" || $0.value == 0x7F })
    }

    @Test
    func `a separator that is a control character parts fields and may stand in a quoted one`() throws(IETF.RFC.`4180`.Error) {
        let format = Format(separator: .tab)
        #expect(try Document("a\t\"b\tc\"", format: format).records.map(\.fields) == [["a", "b\tc"]])
        #expect(throws: Self.error(.control, 1, 3)) { try Document("a\t\0", format: format) }
    }

    @Test(.tags(.`rule TEXTDATA`))
    func `characters outside ASCII are text when read strictly`() throws(IETF.RFC.`4180`.Error) {
        #expect(try Document("é,\u{85}").records.map(\.fields) == [["é", "\u{85}"]])
    }

    @Test
    func `lenient reading takes records of another length and still refuses broken quotes`() throws(IETF.RFC.`4180`.Error) {
        let format = Format(strictness: .lenient)
        let document = try Document("a,b\nc\nd,e,f", format: format)
        #expect(document.records.map(\.fields) == [["a", "b"], ["c"], ["d", "e", "f"]])
        #expect(throws: Self.error(.quote, 2, 2)) { try Document("a\nb\"", format: format) }
        #expect(throws: Self.error(.unclosed, 2, 1)) { try Document("a\n\"b", format: format) }
        #expect(throws: Self.error(.trailing, 2, 4)) { try Document("a\r\"b\"c", format: format) }
    }

    @Test
    func `bytes that are not UTF-8 are refused at the start of their field`() {
        let bytes = [Byte](bitPatterns: [0x61, 0x2C, 0x62, 0xFF])
        #expect(throws: Self.error(.encoding, 1, 3)) { try Document(bytes) }
    }

    @Test(.tags(.`rule header`, .`rule name`))
    func `a header that is said to be present and is not there is refused`() {
        #expect(throws: Self.error(.header, 1, 1)) { try Document("", format: Format(header: .present)) }
    }

    @Test
    func `an error says its place and its reason`() {
        #expect(Self.error(.unclosed, 2, 7).description == "2:7: a quoted field that is not closed")
        let length = IETF.RFC.`4180`.Error.Reason.length(expected: 2, found: 1)
        #expect(length.description == "a record of 1 fields where the first has 2")
    }
}
