import Text

extension IETF.RFC.`4180`.Reader {
    enum State {
        case start
        case plain
        case quoted
        case closed
        case ending(Text.Location)
    }
}
