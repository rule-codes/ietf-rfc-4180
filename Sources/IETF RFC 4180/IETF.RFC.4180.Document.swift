public import Byte
import Text

extension IETF.RFC.`4180` {
    public struct Document: Sendable, Hashable {
        public var header: IETF.RFC.`4180`.Record?

        public var records: [IETF.RFC.`4180`.Record]

        public init(header: IETF.RFC.`4180`.Record? = nil, records: [IETF.RFC.`4180`.Record]) {
            self.header = header
            self.records = records
        }
    }
}

extension IETF.RFC.`4180`.Document {
    @inlinable
    public init(
        _ bytes: some Swift.Sequence<Byte>,
        format: IETF.RFC.`4180`.Format = IETF.RFC.`4180`.Format()
    ) throws(IETF.RFC.`4180`.Error) {
        var reader = IETF.RFC.`4180`.Reader(format: format)
        var records: [IETF.RFC.`4180`.Record] = []
        try reader.read(bytes) { records.append($0) }
        if let last = try reader.finish() { records.append(last) }
        try self.init(read: records, header: format.header)
    }

    @usableFromInline
    init(read records: [IETF.RFC.`4180`.Record], header: IETF.RFC.`4180`.Header) throws(IETF.RFC.`4180`.Error) {
        switch header {
        case .absent: self.init(records: records)

        case .present:
            guard let header = records.first else {
                throw IETF.RFC.`4180`.Error(.header, at: Text.Location(line: 1, column: 1))
            }
            self.init(header: header, records: Array(records.dropFirst()))
        }
    }

    public init(
        _ text: some StringProtocol,
        format: IETF.RFC.`4180`.Format = IETF.RFC.`4180`.Format()
    ) throws(IETF.RFC.`4180`.Error) {
        try self.init(text.utf8.lazy.map(Byte.init(bitPattern:)), format: format)
    }
}
