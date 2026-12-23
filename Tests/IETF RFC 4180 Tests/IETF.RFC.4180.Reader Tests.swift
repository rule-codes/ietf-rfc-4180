import Byte
import IETF_RFC_4180
import Testing

@Suite struct `IETF.RFC.4180.Reader Tests` {
    typealias Record = IETF.RFC.`4180`.Record

    static func records(
        of text: String,
        in size: Int,
        strictness: IETF.RFC.`4180`.Strictness
    ) throws(IETF.RFC.`4180`.Error) -> [Record] {
        let bytes = [Byte](utf8: text)
        var reader = IETF.RFC.`4180`.Reader(format: IETF.RFC.`4180`.Format(strictness: strictness))
        var records: [Record] = []
        for start in stride(from: 0, to: bytes.count, by: size) {
            try reader.read(bytes[start..<min(start + size, bytes.count)]) { records.append($0) }
        }
        if let last = try reader.finish() { records.append(last) }
        return records
    }

    @Test(arguments: 1...12)
    func `records read from pieces of any size are those of the whole`(size: Int) throws(IETF.RFC.`4180`.Error) {
        let expected = [Record("é🙂", "b\"\r\n,"), Record("", "d")]
        let strict = "é🙂,\"b\"\"\r\n,\"\r\n,d\r\n"
        #expect(try Self.records(of: strict, in: size, strictness: .strict) == expected)
        let lenient = [Record("a", "b"), Record("c"), Record(""), Record("d", "e", "f"), Record("g")]
        #expect(try Self.records(of: "a,b\rc\n\nd,e,f\r\ng", in: size, strictness: .lenient) == lenient)
    }

    @Test
    func `a record is given as soon as its line ends`() throws(IETF.RFC.`4180`.Error) {
        var reader = IETF.RFC.`4180`.Reader()
        var records: [Record] = []
        try reader.read([Byte](utf8: "a,b\r")) { records.append($0) }
        #expect(records.isEmpty)
        try reader.read([Byte](utf8: "\nc,")) { records.append($0) }
        #expect(records == [Record("a", "b")])
        #expect(try reader.finish() == Record("c", ""))
    }
}
