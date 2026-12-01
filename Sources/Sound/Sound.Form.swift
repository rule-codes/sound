extension Sound {
    /// How a sound's samples are written into a WAVE form.
    public enum Form: Hashable, Sendable {
        /// Whole numbers of a width in bits: 8, 16, 24 or 32.
        case whole(bits: UInt16)
        /// Thirty-two-bit floating point, bit for bit.
        case float
    }
}

extension Sound.Form {
    /// Whole numbers of 24 bits.
    public static let standard: Self = .whole(bits: 24)
}
