import ASCII
import Byte
import IETF_RFC_4180
import Testing

@Suite struct `IETF.RFC.4180.Document Tests` {
    typealias Document = IETF.RFC.`4180`.Document
    typealias Format = IETF.RFC.`4180`.Format
    typealias Record = IETF.RFC.`4180`.Record

    static let documents: [Document] = [
        Document(records: []),
        Document(records: [Record("")]),
        Document(records: [Record("a"), Record("")]),
        Document(records: [Record("", ""), Record("", "")]),
        Document(records: [Record("a,b;c d", "say \"yes\""), Record("one\r\ntwo\nthree\rfour", "\"")]),
        Document(records: [Record(" spaced ", "naïve 🙂"), Record("\"\"", ",")]),
        Document(header: Record("name", "note"), records: []),
        Document(header: Record("name", "note"), records: [Record("a", "b"), Record("c", "")]),
    ]

    @Test
    func `rule 1: each record is on a line of its own`() throws(IETF.RFC.`4180`.Error) {
        let document = try Document("aaa,bbb,ccc\r\nzzz,yyy,xxx\r\n")
        #expect(document == Document(records: [Record("aaa", "bbb", "ccc"), Record("zzz", "yyy", "xxx")]))
        #expect(String(document) == "aaa,bbb,ccc\r\nzzz,yyy,xxx\r\n")
    }

    @Test
    func `rule 2: the last record may have no line break`() throws(IETF.RFC.`4180`.Error) {
        let text = "aaa,bbb,ccc\r\nzzz,yyy,xxx"
        let document = try Document(text)
        #expect(try document == Document(text + "\r\n"))
        #expect(String(document, format: Format(termination: .unterminated)) == text)
    }

    @Test
    func `rule 3: the first line may be a header, as the caller or the media type's parameter says`() throws {
        let text = "field_name,field_name,field_name\r\naaa,bbb,ccc\r\nzzz,yyy,xxx\r\n"
        let names = Record("field_name", "field_name", "field_name")
        let records = [Record("aaa", "bbb", "ccc"), Record("zzz", "yyy", "xxx")]
        let present = try #require(IETF.RFC.`4180`.Header(rawValue: "present"))
        let absent = try #require(IETF.RFC.`4180`.Header(rawValue: "absent"))
        #expect(IETF.RFC.`4180`.Header(rawValue: "maybe") == nil)
        let document = try Document(text, format: Format(header: present))
        #expect(document == Document(header: names, records: records))
        #expect(String(document) == text)
        #expect(try Document(text, format: Format(header: absent)) == Document(records: [names] + records))
    }

    @Test
    func `rule 4: fields are separated by commas and keep their spaces`() throws(IETF.RFC.`4180`.Error) {
        #expect(try Document("aaa,bbb,ccc").records == [Record("aaa", "bbb", "ccc")])
        #expect(try Document(" aaa ,, ccc").records == [Record(" aaa ", "", " ccc")])
        #expect(try Document("aaa,").records == [Record("aaa", "")])
    }

    @Test
    func `rule 5: a field may be quoted`() throws(IETF.RFC.`4180`.Error) {
        let document = try Document("\"aaa\",\"bbb\",\"ccc\"\r\nzzz,yyy,xxx")
        #expect(document.records == [Record("aaa", "bbb", "ccc"), Record("zzz", "yyy", "xxx")])
    }

    @Test
    func `rule 6: a quoted field may hold line breaks, quotes and commas`() throws(IETF.RFC.`4180`.Error) {
        let text = "\"aaa\",\"b\r\nbb\",\"ccc\"\r\nzzz,yyy,xxx"
        let document = try Document(text)
        #expect(document.records == [Record("aaa", "b\r\nbb", "ccc"), Record("zzz", "yyy", "xxx")])
        #expect(String(document) == "aaa,\"b\r\nbb\",ccc\r\nzzz,yyy,xxx\r\n")
    }

    @Test
    func `rule 7: a quote in a quoted field is doubled`() throws(IETF.RFC.`4180`.Error) {
        let text = "\"aaa\",\"b\"\"bb\",\"ccc\""
        let document = try Document(text)
        #expect(document.records == [Record("aaa", "b\"bb", "ccc")])
        #expect(String(document, format: Format(quoting: .always, termination: .unterminated)) == text)
        #expect(String(document) == "aaa,\"b\"\"bb\",ccc\r\n")
    }

    @Test(arguments: IETF.RFC.`4180`.Quoting.allCases, IETF.RFC.`4180`.Termination.allCases)
    func `what is written is read back`(
        quoting: IETF.RFC.`4180`.Quoting,
        termination: IETF.RFC.`4180`.Termination
    ) throws(IETF.RFC.`4180`.Error) {
        for document in Self.documents {
            for separator in [IETF.RFC.`4180`.Separator.comma, .semicolon, .tab] {
                for ending in [ASCII.Line.Ending.crlf, .lf, .cr] {
                    let format = Format(
                        header: document.header == nil ? .absent : .present,
                        separator: separator,
                        strictness: ending == .crlf ? .strict : .lenient,
                        quoting: quoting,
                        ending: ending,
                        termination: termination
                    )
                    let text = String(document, format: format)
                    #expect(try Document(text, format: format) == document, "\(text)")
                }
            }
        }
    }

    @Test
    func `a control character is written as it is and read back leniently`() throws(IETF.RFC.`4180`.Error) {
        let document = Document(records: [Record("a\tb", "\0")])
        let format = Format(strictness: .lenient)
        #expect(String(document) == "a\tb,\0\r\n")
        #expect(try Document(String(document), format: format) == document)
    }

    @Test
    func `quotes stand only where needed, or always`() {
        let document = Document(records: [Record("a", "b,c", "d;e", "")])
        #expect(String(document) == "a,\"b,c\",d;e,\r\n")
        #expect(String(document, format: Format(separator: .semicolon)) == "a;b,c;\"d;e\";\r\n")
        #expect(String(document, format: Format(quoting: .always)) == "\"a\",\"b,c\",\"d;e\",\"\"\r\n")
    }

    @Test
    func `the line break is chosen, with or without one at the end`() {
        let document = Document(records: [Record("a"), Record("b")])
        #expect(String(document, format: Format(ending: .lf)) == "a\nb\n")
        #expect(String(document, format: Format(ending: .cr, termination: .unterminated)) == "a\rb")
        #expect(String(Document(records: [])).isEmpty)
    }

    @Test
    func `a record of one empty field is written quoted, so that it is not lost`() throws(IETF.RFC.`4180`.Error) {
        #expect(String(Document(records: [Record("")])) == "\"\"\r\n")
        #expect(try Document("\r\n").records == [Record("")])
        #expect(try Document("").records.isEmpty)
    }
}
