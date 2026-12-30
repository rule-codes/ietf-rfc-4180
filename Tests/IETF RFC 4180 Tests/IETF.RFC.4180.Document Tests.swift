import ASCII
import Byte
import Foundation
import IETF_RFC_4180
import IETF_RFC_8259
import Testing
import Text

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

@Suite struct `IETF.RFC.4180.Document Tests` {
    typealias Document = IETF.RFC.`4180`.Document
    typealias Format = IETF.RFC.`4180`.Format
    typealias Record = IETF.RFC.`4180`.Record

    static let spectrum = "https://raw.githubusercontent.com/max-mapper/csv-spectrum/d30e80f8b99d2eecb3778f1d7b9ed1cb425502ec"

    static let cases = [
        "comma_in_quotes", "empty", "empty_crlf", "escaped_quotes", "json", "location_coordinates", "newlines", "newlines_crlf",
        "quotes_and_newlines", "simple", "simple_crlf", "utf8",
    ]

    static let differences = [
        "location_coordinates": "refused: a quote stands in a field that is not quoted, which section 2 rule 5 forbids"
    ]

    static func fetch(_ path: String) async throws -> [Byte] {
        let url = try #require(URL(string: "\(spectrum)/\(path)"))
        let (data, response) = try await URLSession.shared.data(from: url)
        try #require((response as? HTTPURLResponse)?.statusCode == 200, "\(url)")
        return data.map { Byte($0) }
    }

    static func csv(_ name: String) async throws -> [Byte] {
        let stored = try await fetch("csvs/\(name).csv")
        guard name.hasSuffix("_crlf") else { return stored }
        let feed = Byte(bitPattern: ASCII.Code.lf.underlying)
        let returned = Byte(bitPattern: ASCII.Code.cr.underlying)
        return stored.flatMap { $0 == feed ? [returned, feed] : [$0] }
    }

    static func matches(_ document: Document, _ expected: IETF.RFC.`8259`.Value) -> Bool {
        let objects = expected.array ?? [expected]
        guard let names = document.header?.fields, objects.count == document.records.count else { return false }
        return zip(document.records, objects).allSatisfy { record, object in
            record.fields.count == names.count && zip(names, record.fields).allSatisfy { object[$0]?.string == $1 }
        }
    }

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

    @Test(.tags(.`section 2`, .`rule file`, .`rule CRLF`, .`rule CR`, .`rule LF`))
    func `rule 1: each record is on a line of its own`() throws(IETF.RFC.`4180`.Error) {
        let document = try Document("aaa,bbb,ccc\r\nzzz,yyy,xxx\r\n")
        #expect(document == Document(records: [Record("aaa", "bbb", "ccc"), Record("zzz", "yyy", "xxx")]))
        #expect(String(document) == "aaa,bbb,ccc\r\nzzz,yyy,xxx\r\n")
    }

    @Test(.tags(.`section 2`, .`rule file`, .`rule CRLF`, .`rule CR`, .`rule LF`))
    func `rule 2: the last record may have no line break`() throws(IETF.RFC.`4180`.Error) {
        let text = "aaa,bbb,ccc\r\nzzz,yyy,xxx"
        let document = try Document(text)
        #expect(try document == Document(text + "\r\n"))
        #expect(String(document, format: Format(termination: .unterminated)) == text)
    }

    @Test(.tags(.`section 2`, .`rule header`, .`rule name`))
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

    @Test(.tags(.`section 2`, .`rule record`, .`rule field`, .`rule COMMA`, .`rule non-escaped`))
    func `rule 4: fields are separated by commas and keep their spaces`() throws(IETF.RFC.`4180`.Error) {
        #expect(try Document("aaa,bbb,ccc").records == [Record("aaa", "bbb", "ccc")])
        #expect(try Document(" aaa ,, ccc").records == [Record(" aaa ", "", " ccc")])
        #expect(try Document("aaa,").records == [Record("aaa", "")])
    }

    @Test(.tags(.`section 2`, .`rule escaped`, .`rule DQUOTE`))
    func `rule 5: a field may be quoted`() throws(IETF.RFC.`4180`.Error) {
        let document = try Document("\"aaa\",\"bbb\",\"ccc\"\r\nzzz,yyy,xxx")
        #expect(document.records == [Record("aaa", "bbb", "ccc"), Record("zzz", "yyy", "xxx")])
    }

    @Test(.tags(.`section 2`, .`rule escaped`, .`rule DQUOTE`))
    func `rule 6: a quoted field may hold line breaks, quotes and commas`() throws(IETF.RFC.`4180`.Error) {
        let text = "\"aaa\",\"b\r\nbb\",\"ccc\"\r\nzzz,yyy,xxx"
        let document = try Document(text)
        #expect(document.records == [Record("aaa", "b\r\nbb", "ccc"), Record("zzz", "yyy", "xxx")])
        #expect(String(document) == "aaa,\"b\r\nbb\",ccc\r\nzzz,yyy,xxx\r\n")
    }

    @Test(.tags(.`section 2`, .`rule escaped`, .`rule DQUOTE`))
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

    @Test
    func `every case of csv-spectrum is read as its JSON says`() async throws {
        var differing: [String] = []
        var strict: [String] = []
        for name in Self.cases {
            let csv = try await Self.csv(name)
            let expected = try IETF.RFC.`8259`.Decode.parse(try await Self.fetch("json/\(name).json"))
            do throws(IETF.RFC.`4180`.Error) {
                let document = try Document(csv, format: Format(header: .present, strictness: .lenient))
                if !Self.matches(document, expected) { differing.append(name) }
            } catch {
                #expect(error == IETF.RFC.`4180`.Error(.quote, at: Text.Location(line: 2, column: 24)), "\(name)")
                differing.append(name)
            }
            do throws(IETF.RFC.`4180`.Error) {
                let document = try Document(csv, format: Format(header: .present))
                #expect(try Document(csv, format: Format(header: .present, strictness: .lenient)) == document, "\(name)")
                strict.append(name)
            } catch {
                #expect(error.reason == .ending || error.reason == .quote, "\(name): \(error)")
            }
        }
        #expect(differing == Self.differences.keys.sorted())
        #expect(strict == ["empty_crlf", "newlines_crlf", "simple_crlf"])
        #expect(Self.cases.count == 12)
    }
}
