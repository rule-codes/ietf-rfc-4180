import ASCII
public import Byte

extension IETF.RFC.`4180`.Record {
    public func serialize(
        into buffer: inout some RangeReplaceableCollection<Byte>,
        format: IETF.RFC.`4180`.Format = IETF.RFC.`4180`.Format()
    ) {
        for (index, field) in fields.enumerated() {
            if index > 0 { buffer.append(format.separator.code.byte) }
            guard format.quoting == .always || fields == [""] || Self.needsQuotes(field, separator: format.separator) else {
                buffer.append(contentsOf: field.utf8.lazy.map(Byte.init(bitPattern:)))
                continue
            }
            let quote = ASCII.Code.quotationMark
            buffer.append(quote.byte)
            for octet in field.utf8 {
                if octet == quote.underlying { buffer.append(quote.byte) }
                buffer.append(Byte(bitPattern: octet))
            }
            buffer.append(quote.byte)
        }
    }

    private static func needsQuotes(_ field: String, separator: IETF.RFC.`4180`.Separator) -> Bool {
        field.utf8.contains { octet in
            switch octet {
            case separator.code.underlying, ASCII.Code.quotationMark.underlying: true
            case ASCII.Code.cr.underlying, ASCII.Code.lf.underlying: true
            default: false
            }
        }
    }
}
