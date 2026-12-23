#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_4180
    import Testing

    extension Allocations {
        static let row = IETF.RFC.`4180`.Record("a", "b")
        static let document = IETF.RFC.`4180`.Document(header: row, records: [row, row])
        static let text = "a,b\r\nc,d\r\n"
        static let bytes = [Byte](utf8: text)

        static func buffer() -> [Byte] {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            return buffer
        }

        @Test
        func `writing allocates nothing but the buffer`() {
            Self.record("IETF.RFC.`4180`.Record.serialize(into:format:)", expected: 1) {
                var buffer = Self.buffer()
                Self.row.serialize(into: &buffer)
                Benchmark.consume(buffer)
            }
            Self.record("IETF.RFC.`4180`.Document.serialize(into:format:)", expected: 1) {
                var buffer = Self.buffer()
                Self.document.serialize(into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `the coder allocates nothing but the buffer when it writes`() {
            Self.record("IETF.RFC.`4180`.Document.Coder.serialize(_:into:)", expected: 1) {
                var buffer = Self.buffer()
                do throws(IETF.RFC.`4180`.Error) {
                    try IETF.RFC.`4180`.Document.coder.serialize(Self.document, into: &buffer)
                } catch {
                    Issue.record(error)
                }
                Benchmark.consume(buffer)
            }
        }

        // CEILING: Reading needs the octets of the field at hand, one array of fields for each record, and the array of
        //   records; the arrays grow once, the fields only in the first record.
        @Test
        func `reading allocates the records and the field at hand`() {
            Self.record("IETF.RFC.`4180`.Document.init(_: some StringProtocol, format: IETF.RFC.`4180`.Format)", expected: 6) {
                do throws(IETF.RFC.`4180`.Error) {
                    Benchmark.consume(try IETF.RFC.`4180`.Document(Self.text))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("IETF.RFC.`4180`.Document.init(_: some Swift.Sequence<Byte>, format: IETF.RFC.`4180`.Format)", expected: 6) {
                do throws(IETF.RFC.`4180`.Error) {
                    Benchmark.consume(try IETF.RFC.`4180`.Document(Self.bytes))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("IETF.RFC.`4180`.Reader.read(_:record:)", expected: 4) {
                var reader = IETF.RFC.`4180`.Reader()
                do throws(IETF.RFC.`4180`.Error) {
                    try reader.read(Self.bytes) { Benchmark.consume($0) }
                } catch {
                    Issue.record(error)
                }
            }
        }

        // CEILING: The arguments after the first come as an array, and the fields are another. The text is written as
        //   bytes before it is a string.
        @Test
        func `a record of given fields and a document's text allocate their storage`() {
            Self.record("IETF.RFC.`4180`.Record.init(_:_:)", expected: 2) {
                Benchmark.consume(IETF.RFC.`4180`.Record("a", "b"))
            }
            Self.record("String.init(_:format:)", expected: 2) {
                Benchmark.consume(String(Self.document))
            }
        }
    }
#endif
