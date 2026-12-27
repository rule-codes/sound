public import Microsoft_RIFF
import Numeric
public import Rational
public import Signal

extension Signal where Sample == Float {
    public init(_ wave: Microsoft.RIFF.WAVE) throws(Sound.Error) {
        let format = wave.format
        let samples: [Float]
        switch format.encoding {
        case .integer:
            guard let wholes = wave.wholes else { throw .encoding(format.encoding, bits: format.bits) }
            let container = (Int(format.bits) + 7) / 8 * 8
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
        let rest = samples.count % Swift.max(Int(format.channels), 1)
        do throws(Signal<Float>.Error) {
            let kept = rest > 0 ? Array(samples.dropLast(rest)) : samples
            try self.init(rate: rate, channels: Cardinal(UInt(format.channels)), samples: kept)
        } catch {
            throw .signal(error)
        }
    }
}

extension Signal where Sample == Float {
    public func spliced(_ stretches: [Range<Rational>]) throws(Error) -> Self {
        let available = UInt(bitPattern: Int(bitPattern: count))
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
