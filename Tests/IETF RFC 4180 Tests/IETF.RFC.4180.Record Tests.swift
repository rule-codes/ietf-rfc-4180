import IETF_RFC_4180
import Testing

@Suite struct `IETF.RFC.4180.Record Tests` {
    @Test(.tags(.`rule record`, .`rule field`, .`rule COMMA`))
    func `a record has one field or more`() {
        #expect(IETF.RFC.`4180`.Record([]) == nil)
        #expect(IETF.RFC.`4180`.Record(["a", "b"]) == IETF.RFC.`4180`.Record("a", "b"))
        #expect(IETF.RFC.`4180`.Record("").fields == [""])
    }
}
