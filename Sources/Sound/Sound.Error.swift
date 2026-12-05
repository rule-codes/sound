public import Microsoft_RIFF
public import Signal

extension Sound {
    public enum Error: Swift.Error, Hashable, Sendable {
        /// A WAVE encoding and width this package does not read, or a width it does not write.
        case encoding(Microsoft.RIFF.WAVE.Encoding, bits: UInt16)
        /// The WAVE form's own refusal.
        case wave(Microsoft.RIFF.WAVE.Error)
        /// The signal's own refusal.
        case signal(Signal<Float>.Error)
        /// A rate that is not a whole number of ticks a second fitting 32 bits, or a WAVE's rate of zero.
        case rate
        /// More channels than 16 bits can count.
        case channels
    }
}
