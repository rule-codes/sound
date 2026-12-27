import Microsoft_RIFF
import Signal
import Sound
import Testing

@Suite struct `WAVE Tests` {
    static let rate: Rate = {
        do { return try Rate(Integer(44_100)) } catch { preconditionFailure("44100 is a positive rate") }
    }()

    static func wholes(bits: UInt16, ticks: Int = 64) -> [Int32] {
        let top = Int64(1) << (bits - 1)
        return (0..<(ticks * 3)).map { index in
            switch index {
            case 0: Int32(-top)
            case 1: Int32(top - 1)
            case 2: 0
            default: Int32((Int64(index) * 7_919 * (top / 97 + 1)) % (2 * top) - top)
            }
        }
    }

    @Test(arguments: [UInt16(8), 16, 24])
    func `whole numbers read as a sound and written back at their width are the same bytes`(bits: UInt16) throws {
        let wave = try Microsoft.RIFF.WAVE(rate: 44_100, channels: 3, bits: bits, wholes: Self.wholes(bits: bits))
        let sound = try Signal<Float>(wave)
        #expect(sound.channels == 3 && sound.count == 64 && sound.rate == Self.rate)
        let written = try Microsoft.RIFF.WAVE(sound, as: .whole(bits: bits))
        #expect(written == wave)
        #expect(try written.serialize() == wave.serialize())
    }

    @Test func `32-bit whole numbers a float holds exactly are the same bytes, and any other within a float's precision`() throws {
        let held = Self.wholes(bits: 32).map { $0 & ~0xFF }
        let wave = try Microsoft.RIFF.WAVE(rate: 44_100, channels: 3, bits: 32, wholes: held)
        #expect(try Microsoft.RIFF.WAVE(try Signal<Float>(wave), as: .whole(bits: 32)) == wave)
        let any = Self.wholes(bits: 32)
        let back = try #require(try Microsoft.RIFF.WAVE(try Signal<Float>(try Microsoft.RIFF.WAVE(rate: 44_100, channels: 3, bits: 32, wholes: any)), as: .whole(bits: 32)).wholes)
        #expect(zip(any, back).allSatisfy { abs(Int64($0) - Int64($1)) <= 128 })
    }

    @Test func `floats in are floats out, bit for bit`() throws {
        let floats: [Float] = [0, -0.0, 1, -1, 1.5, -3, .infinity, .leastNonzeroMagnitude, 0.123456789, -0.987654321]
        let wave = try Microsoft.RIFF.WAVE(rate: 44_100, channels: 2, floats: floats)
        let sound = try Signal<Float>(wave)
        #expect(sound.samples.map(\.bitPattern) == floats.map(\.bitPattern))
        let written = try Microsoft.RIFF.WAVE(sound, as: .float)
        #expect(written == wave)
    }

    @Test func `64-bit floats are narrowed to Float`() throws {
        let wave = try Microsoft.RIFF.WAVE(rate: 44_100, channels: 1, doubles: [0.5, -0.25, 0.1])
        #expect(try Signal<Float>(wave).samples == [0.5, -0.25, Float(0.1)])
    }

    @Test(arguments: [UInt16(8), 16, 24, 32])
    func `1 is the largest value, −1 exactly the smallest, beyond them is held, and not a number is 0`(bits: UInt16) throws {
        let sound = try Signal<Float>(rate: Self.rate, channels: 1, samples: [1, -1, 2, -2, .infinity, -.infinity, .nan, 0])
        let wholes = try #require(try Microsoft.RIFF.WAVE(sound, as: .whole(bits: bits)).wholes)
        let top = Int32(truncatingIfNeeded: (Int64(1) << (bits - 1)) - 1)
        let bottom = Int32(truncatingIfNeeded: -(Int64(1) << (bits - 1)))
        #expect(wholes == [top, bottom, top, bottom, top, bottom, 0, 0])
        #expect(try Signal<Float>(try Microsoft.RIFF.WAVE(sound, as: .whole(bits: bits))).samples[1] == -1)
    }

    @Test func `whole numbers round to the nearest, ties to even`() throws {
        let step: Float = 1.0 / 128
        let sound = try Signal<Float>(rate: Self.rate, channels: 1, samples: [step * 0.5, step * 1.5, step * 2.5, step * 0.49, -step * 0.5])
        #expect(try Microsoft.RIFF.WAVE(sound, as: .whole(bits: 8)).wholes == [0, 2, 2, 0, 0])
    }

    @Test func `channel order and tick order are kept`() throws {
        let channels: [[Float]] = [[0.5, -0.5, 0.25], [0.125, 0, -1], [-0.75, 0.375, 0.0625]]
        let sound = try Signal(rate: Self.rate, channels: channels)
        let wave = try Microsoft.RIFF.WAVE(sound)
        #expect(wave.format.channels == 3 && wave.count == 3)
        let back = try Signal<Float>(wave)
        #expect(try (0..<3).map { try back.channel(Ordinal(UInt($0))) } == channels)
    }

    @Test(arguments: [UInt32(8_000), 44_100, 48_000, 96_000, 192_000, UInt32.max])
    func `the rate round-trips exactly`(hertz: UInt32) throws {
        let sound = try Signal<Float>(rate: try Rate(Integer(hertz)), channels: 1, samples: [0.5])
        let wave = try Microsoft.RIFF.WAVE(sound)
        #expect(wave.format.rate == hertz)
        #expect(try Signal<Float>(wave).rate == sound.rate)
    }

    @Test func `a rate that is no whole number of ticks a second fitting 32 bits fails with rate`() throws {
        let fraction = try Signal<Float>(rate: try Rate(Integer(30_000), per: Integer(1_001)), channels: 1, samples: [0])
        #expect(throws: Sound.Error.rate) { try Microsoft.RIFF.WAVE(fraction) }
        let wide = try Signal<Float>(rate: try Rate(Integer(UInt64(UInt32.max) + 1)), channels: 1, samples: [0])
        #expect(throws: Sound.Error.rate) { try Microsoft.RIFF.WAVE(wide) }
        let none = Microsoft.RIFF.WAVE(format: .init(encoding: .integer, channels: 1, rate: 0, bits: 16), data: [])
        #expect(throws: Sound.Error.rate) { try Signal<Float>(none) }
    }

    @Test func `more channels than 16 bits count fail with channels`() throws {
        let sound = try Signal<Float>(rate: Self.rate, channels: Cardinal(UInt(UInt16.max) + 1), samples: [])
        #expect(throws: Sound.Error.channels) { try Microsoft.RIFF.WAVE(sound) }
    }

    @Test func `a width or encoding this package does not read or write fails with encoding`() throws {
        let sound = try Signal<Float>(rate: Self.rate, channels: 1, samples: [0])
        #expect(throws: Sound.Error.encoding(.integer, bits: 12)) { try Microsoft.RIFF.WAVE(sound, as: .whole(bits: 12)) }
        let other = Microsoft.RIFF.WAVE(format: .init(encoding: .other(2), channels: 1, rate: 44_100, bits: 4), data: [Byte(bitPattern: 0)])
        #expect(throws: Sound.Error.encoding(.other(2), bits: 4)) { try Signal<Float>(other) }
        let half = Microsoft.RIFF.WAVE(format: .init(encoding: .float, channels: 1, rate: 44_100, bits: 16), data: [Byte(bitPattern: 0), Byte(bitPattern: 0)])
        #expect(throws: Sound.Error.encoding(.float, bits: 16)) { try Signal<Float>(half) }
        for bits in [UInt16(0), 33, .max] {
            let whole = Microsoft.RIFF.WAVE(format: .init(encoding: .integer, channels: 1, rate: 44_100, bits: bits), data: [Byte(bitPattern: 0)])
            #expect(throws: Sound.Error.encoding(.integer, bits: bits)) { try Signal<Float>(whole) }
        }
    }

    @Test func `a width that is not a multiple of eight is divided by its container`() throws {
        let wave = try Microsoft.RIFF.WAVE(rate: 44_100, channels: 1, bits: 12, wholes: [16_384, -32_768])
        #expect(try Signal<Float>(wave).samples == [0.5, -1])
    }

    @Test func `a tick wider than 16 bits count keeps every sample`() throws {
        let channels: UInt16 = 40_000
        let wave = try Microsoft.RIFF.WAVE(rate: 44_100, channels: channels, integers: [Int16](repeating: 16_384, count: 2 * Int(channels)))
        let sound = try Signal<Float>(wave)
        #expect(sound.channels == Cardinal(UInt(channels)) && sound.count == 2)
        #expect(sound.samples.allSatisfy { $0 == 0.5 })
    }

    @Test func `a WAVE of no channels fails with channels`() {
        let none = Microsoft.RIFF.WAVE(format: .init(encoding: .integer, channels: 0, rate: 44_100, bits: 16), data: [])
        #expect(throws: Sound.Error.signal(.channels)) { try Signal<Float>(none) }
    }

    @Test func `bytes past the last whole tick are left out`() throws {
        var wave = try Microsoft.RIFF.WAVE(rate: 44_100, channels: 2, bits: 16, wholes: [1, 2, 3, 4])
        wave.data += [Byte(bitPattern: 0), Byte(bitPattern: 0)]
        #expect(try Signal<Float>(wave).count == 2)
    }
}
