import ASCII
public import Byte
import Cardinal
import Text

extension IETF.RFC.`4180` {
    public struct Reader: Sendable {
        public let format: IETF.RFC.`4180`.Format

        var state = State.start

        var field: [UInt8] = []

        var fields: [String] = []

        var expected: Int?

        var here = Text.Location(line: 1, column: 1)

        var start = Text.Location(line: 1, column: 1)

        var first = Text.Location(line: 1, column: 1)

        var isAfterReturn = false

        public init(format: IETF.RFC.`4180`.Format = IETF.RFC.`4180`.Format()) {
            self.format = format
        }
    }
}

extension IETF.RFC.`4180`.Reader {
    @inlinable
    public mutating func read(
        _ piece: some Swift.Sequence<Byte>,
        record body: (IETF.RFC.`4180`.Record) -> Void
    ) throws(IETF.RFC.`4180`.Error) {
        for byte in piece {
            if let record = try read(byte.bitPattern) { body(record) }
        }
    }

    @usableFromInline
    mutating func read(_ octet: UInt8) throws(IETF.RFC.`4180`.Error) -> IETF.RFC.`4180`.Record? {
        let record = try take(octet)
        advance(past: octet)
        return record
    }

    public mutating func finish() throws(IETF.RFC.`4180`.Error) -> IETF.RFC.`4180`.Record? {
        switch state {
        case .start where fields.isEmpty: return nil

        case .quoted: throw IETF.RFC.`4180`.Error(.unclosed, at: start)

        case .ending(let place): throw IETF.RFC.`4180`.Error(.ending, at: place)

        case .start, .plain, .closed: return try endRecord()
        }
    }
}

extension IETF.RFC.`4180`.Reader {
    private mutating func take(_ octet: UInt8) throws(IETF.RFC.`4180`.Error) -> IETF.RFC.`4180`.Record? {
        switch state {
        case .quoted:
            if octet == ASCII.Code.quotationMark.underlying {
                state = .closed
            } else {
                if octet != ASCII.Code.cr.underlying, octet != ASCII.Code.lf.underlying { try admit(octet) }
                field.append(octet)
            }
            return nil

        case .ending(let place):
            guard octet == ASCII.Code.lf.underlying else { throw IETF.RFC.`4180`.Error(.ending, at: place) }
            return try endRecord()

        case .start:
            if isAfterReturn, octet == ASCII.Code.lf.underlying { return nil }
            start = here
            if fields.isEmpty { first = here }

        case .plain, .closed: break
        }
        switch octet {
        case format.separator.code.underlying:
            try endField()
            return nil

        case ASCII.Code.cr.underlying where format.strictness == .strict:
            state = .ending(here)
            return nil

        case ASCII.Code.lf.underlying where format.strictness == .strict: throw IETF.RFC.`4180`.Error(.ending, at: here)

        case ASCII.Code.cr.underlying, ASCII.Code.lf.underlying: return try endRecord()

        case ASCII.Code.quotationMark.underlying: try quote()

        default: try append(octet)
        }
        return nil
    }

    private mutating func quote() throws(IETF.RFC.`4180`.Error) {
        switch state {
        case .start: state = .quoted

        case .closed:
            field.append(ASCII.Code.quotationMark.underlying)
            state = .quoted

        case .plain, .quoted, .ending: throw IETF.RFC.`4180`.Error(.quote, at: here)
        }
    }

    private mutating func append(_ octet: UInt8) throws(IETF.RFC.`4180`.Error) {
        if case .closed = state { throw IETF.RFC.`4180`.Error(.trailing, at: here) }
        try admit(octet)
        field.append(octet)
        state = .plain
    }

    private func admit(_ octet: UInt8) throws(IETF.RFC.`4180`.Error) {
        guard format.strictness == .strict, ASCII.Classification.isControl(octet), octet != format.separator.code.underlying else { return }
        throw IETF.RFC.`4180`.Error(.control, at: here)
    }

    private mutating func endField() throws(IETF.RFC.`4180`.Error) {
        guard let text = String(validating: field, as: UTF8.self) else { throw IETF.RFC.`4180`.Error(.encoding, at: start) }
        if fields.isEmpty, let expected { fields.reserveCapacity(expected) }
        fields.append(text)
        field.removeAll(keepingCapacity: true)
        state = .start
    }

    private mutating func endRecord() throws(IETF.RFC.`4180`.Error) -> IETF.RFC.`4180`.Record? {
        try endField()
        let count = expected ?? fields.count
        guard format.strictness == .lenient || fields.count == count else {
            throw IETF.RFC.`4180`.Error(.length(expected: Cardinal(UInt(clamping: count)), found: Cardinal(UInt(fields.count))), at: first)
        }
        expected = count
        defer { fields = [] }
        return IETF.RFC.`4180`.Record(fields)
    }

    private mutating func advance(past octet: UInt8) {
        let isReturn = octet == ASCII.Code.cr.underlying
        let isFeed = octet == ASCII.Code.lf.underlying
        here = Text.Location(
            line: isReturn || (isFeed && !isAfterReturn) ? Text.Line.Number(here.line.underlying &+ 1) : here.line,
            column: isReturn || isFeed ? 1 : Text.Line.Column(_unchecked: here.column.underlying.add.saturating(.one))
        )
        isAfterReturn = isReturn
    }
}
