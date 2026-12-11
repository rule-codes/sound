public import Microsoft_RIFF
public import Signal

extension Sound {
    public enum Error: Swift.Error, Hashable, Sendable {
        case encoding(Microsoft.RIFF.WAVE.Encoding, bits: UInt16)
        case wave(Microsoft.RIFF.WAVE.Error)
        case signal(Signal<Float>.Error)
        case rate
        case channels
    }
}
