public import Byte
public import Coder
public import Cursor
import Parser
import Serializer

extension IETF.RFC.`4180`.Document {
    public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
        public let format: IETF.RFC.`4180`.Format

        public init(format: IETF.RFC.`4180`.Format = IETF.RFC.`4180`.Format()) {
            self.format = format
        }
    }

    public static var coder: Coder<ArraySlice<Byte>, [Byte]> { Coder() }
}

extension IETF.RFC.`4180`.Document.Coder {
    public typealias Output = IETF.RFC.`4180`.Document

    public typealias Failure = IETF.RFC.`4180`.Error

    public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
        var bytes: [Byte] = []
        while let byte = input.next() { bytes.append(byte) }
        return try IETF.RFC.`4180`.Document(bytes, format: format)
    }

    public borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
        output.serialize(into: &buffer, format: format)
    }
}

extension IETF.RFC.`4180`.Document.Coder: Swift.Sendable where Input: Swift.Sendable, Buffer: Swift.Sendable {}
extension IETF.RFC.`4180`.Document.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
extension IETF.RFC.`4180`.Document.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
