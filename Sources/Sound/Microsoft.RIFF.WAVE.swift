public import Microsoft_RIFF
public import Signal

extension Microsoft.RIFF.WAVE {
    public init(_ sound: Signal<Float>, as form: Sound.Form = .standard) throws(Sound.Error) {
        let frequency = sound.rate.frequency
        guard frequency.denominator == .one, let rate = frequency.numerator.exactly(UInt32.self) else { throw .rate }
        guard let channels = UInt16(exactly: Int(bitPattern: sound.channels)) else { throw .channels }
        if case .whole(let bits) = form, ![8, 16, 24, 32].contains(bits) { throw .encoding(.integer, bits: bits) }
        do throws(Microsoft.RIFF.WAVE.Error) {
            switch form {
            case .float:
                try self.init(rate: rate, channels: channels, floats: sound.samples)

            case .whole(let bits):
                let scale = Double(sign: .plus, exponent: Int(bits) - 1, significand: 1)
                let wholes = sound.samples.map { sample -> Int32 in
                    guard !sample.isNaN else { return 0 }
                    let scaled = (Double(sample) * scale).rounded(.toNearestOrEven)
                    return Int32(Swift.min(Swift.max(scaled, -scale), scale - 1))
                }
                try self.init(rate: rate, channels: channels, bits: bits, wholes: wholes)
            }
        } catch {
            throw .wave(error)
        }
    }
}
