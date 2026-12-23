import ASCII
public import Byte

extension IETF.RFC.`4180`.Document {
    public func serialize(
        into buffer: inout some RangeReplaceableCollection<Byte>,
        format: IETF.RFC.`4180`.Format = IETF.RFC.`4180`.Format()
    ) {
        header?.serialize(into: &buffer, format: format)
        var isFirst = header == nil
        for record in records {
            if !isFirst { Self.end(format.ending, into: &buffer) }
            record.serialize(into: &buffer, format: format)
            isFirst = false
        }
        if !isFirst, format.termination == .terminated { Self.end(format.ending, into: &buffer) }
    }

    private static func end(_ ending: ASCII.Line.Ending, into buffer: inout some RangeReplaceableCollection<Byte>) {
        switch ending {
        case .cr: buffer.append(ASCII.Code.cr.byte)

        case .lf: buffer.append(ASCII.Code.lf.byte)

        case .crlf:
            buffer.append(ASCII.Code.cr.byte)
            buffer.append(ASCII.Code.lf.byte)
        }
    }
}

extension String {
    public init(
        _ document: IETF.RFC.`4180`.Document,
        format: IETF.RFC.`4180`.Format = IETF.RFC.`4180`.Format()
    ) {
        var bytes: [Byte] = []
        document.serialize(into: &bytes, format: format)
        self.init(decoding: bytes, as: UTF8.self)
    }
}
