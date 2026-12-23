import Byte
import Coder
import IETF_RFC_4180
import Serializer
import Testing

@Suite struct `IETF.RFC.4180.Document.Coder Tests` {
    @Test
    func `the coder reads and writes a document`() throws(IETF.RFC.`4180`.Error) {
        let bytes = [Byte](utf8: "a,\"b\"\"\"\r\nc,d\r\n")
        let coder = IETF.RFC.`4180`.Document.coder
        var input = bytes[...]
        let document = try coder.parse(&input)
        #expect(input.isEmpty)
        #expect(document.records == [IETF.RFC.`4180`.Record("a", "b\""), IETF.RFC.`4180`.Record("c", "d")])
        #expect(try coder.serialize(document) == bytes)
    }
}
