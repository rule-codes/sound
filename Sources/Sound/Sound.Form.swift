extension Sound {
    public enum Form: Hashable, Sendable {
        case whole(bits: UInt16)
        case float
    }
}

extension Sound.Form {
    public static let standard: Self = .whole(bits: 24)
}
