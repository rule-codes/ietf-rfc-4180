#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_4180
    import Testing

    extension Allocations {
        static let table = IETF.RFC.`4180`.Record("a", "b")

        @Test
        func `Record writes into a buffer with room`() {
            Self.record("IETF.RFC.`4180`.Record.serialize(into:format:)", expected: 1) {
                var buffer: [Byte] = []
                buffer.reserveCapacity(64)
                Self.table.serialize(into: &buffer)
                Benchmark.consume(buffer)
            }
        }
    }
#endif
