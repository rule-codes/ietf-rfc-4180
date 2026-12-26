public import Cardinal

extension IETF.RFC.`4180`.Error {
    public enum Reason: Sendable, Hashable {
        case quote
        case unclosed
        case trailing
        case ending
        case encoding
        case control
        case header
        case length(expected: Cardinal, found: Cardinal)
    }
}

extension IETF.RFC.`4180`.Error.Reason: CustomStringConvertible {
    public var description: String {
        switch self {
        case .quote: "a quote in a field that is not quoted"
        case .unclosed: "a quoted field that is not closed"
        case .trailing: "text after the closing quote of a field"
        case .ending: "a line break that is not CRLF"
        case .encoding: "a field that is not UTF-8"
        case .control: "a control character"
        case .header: "no header"
        case .length(let expected, let found): "a record of \(found) fields where the first has \(expected)"
        }
    }
}
