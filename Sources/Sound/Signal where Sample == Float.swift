public import Microsoft_RIFF
import Numeric
public import Rational
public import Signal

extension Signal where Sample == Float {
    /// The sound a WAVE form holds, full scale at 1, at the form's rate, its channels and ticks in their order.
    ///
    /// Whole numbers of 1 to 32 bits are divided by 2 to the power of the bits of their bytes less one, so 24 bits
    /// run from −1 to just under 1 in steps of 2⁻²³; 32-bit floats are taken as they are and 64-bit floats narrowed
    /// to `Float`. Bytes past the last whole tick are left out. Any other encoding or width fails with `.encoding`, a
    /// rate of zero with `.rate`, and a form of no channels with `.signal(.channels)`.
    public init(_ wave: Microsoft.RIFF.WAVE) throws(Sound.Error) {
        let format = wave.format
        let samples: [Float]
        switch format.encoding {
        case .integer:
            guard let wholes = wave.wholes else { throw .encoding(format.encoding, bits: format.bits) }
            let container = Int(format.bits + 7) / 8 * 8
            let scale = Float(sign: .plus, exponent: container - 1, significand: 1)
            samples = wholes.map { Float($0) / scale }

        case .float:
            if let floats = wave.floats {
                samples = floats
            } else if let doubles = wave.doubles {
                samples = doubles.map { Float($0) }
            } else {
                throw .encoding(format.encoding, bits: format.bits)
            }

        case .other:
            throw .encoding(format.encoding, bits: format.bits)
        }
        let rate: Rate
        do throws(Rate.Error) {
            rate = try Rate(Integer(format.rate))
        } catch {
            throw .rate
        }
        let ticks = wave.count * Int(format.channels)
        do throws(Signal<Float>.Error) {
            try self.init(rate: rate, channels: Cardinal(UInt(format.channels)), samples: Array(samples.prefix(ticks)))
        } catch {
            throw .signal(error)
        }
    }
}

extension Signal where Sample == Float {
    public func spliced(_ stretches: [Range<Rational>]) throws(Error) -> Self {
        let available = UInt(Int(bitPattern: count))
        func tick(_ instant: Rational) -> UInt { Swift.min(rate.nearest(to: instant).clamped(UInt.self), available) }
        var joined = try cropped(from: .zero, count: .zero)
        for stretch in stretches {
            let from = tick(stretch.lowerBound)
            let until = tick(stretch.upperBound)
            guard until > from else { continue }
            joined = try joined.appending(cropped(from: Ordinal(from), count: Cardinal(until - from)))
        }
        return joined
    }
}
