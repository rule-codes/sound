#if File && Decoding && canImport(AVFoundation)
    import File_System
    import Numeric
    import Sound
    import Sound_Decoding
    import Sound_File
    import Testing

    @Suite struct `Decoding Tests` {
        static let rate: Rate = {
            do { return try Rate(Integer(48_000)) } catch { preconditionFailure("48000 is a positive rate") }
        }()

        /// One second of two different tones at 48 kHz, written as 24-bit WAVE in a directory of its own.
        static func written() throws -> (sound: Signal<Float>, path: File.Path) {
            let sound = try Signal(rate: rate, channels: 2, count: 48_000) { tick, channel in
                let t = Double(Int(bitPattern: tick)) / 48_000
                let hertz = channel == .zero ? 440.0 : 660.0
                return Float(0.5 * Double.math.sin(2 * Double.pi * hertz * t))
            }
            let directory = try File.Path.Temporary.deterministic(prefix: "sound-", key: Swift.String(UInt64.random(in: 0...UInt64.max)), suffix: "")
            try File.Directory(directory).create.recursive()
            let path = directory / "tone.wav"
            try sound.write(to: path)
            return (sound, path)
        }

        static func level(_ samples: [Float]) -> Float {
            (samples.reduce(0) { $0 + $1 * $1 } / Float(Swift.max(samples.count, 1))).squareRoot()
        }

        @Test func `a WAVE decodes at its own rate to its length and, after the first 50 ms, its samples`() throws {
            let (sound, path) = try Self.written()
            let decoded = try Signal<Float>(decoding: path, rate: Self.rate)
            #expect(decoded.channels == 2 && decoded.rate == Self.rate)
            #expect(decoded.count >= 47_996 && decoded.count <= 48_004)
            for channel in [Ordinal.zero, Ordinal(UInt(1))] {
                let (heard, original) = (decoded.channel(channel), sound.channel(channel))
                #expect((2_400..<heard.count).allSatisfy { abs(heard[$0] - original[$0]) < 0.001 })
            }
        }

        @Test func `twice as fast is half as long and as loud`() throws {
            let (sound, path) = try Self.written()
            let quick = try Signal<Float>(decoding: path, rate: Self.rate, faster: 2)
            #expect(quick.count >= 23_996 && quick.count <= 24_004)
            let middle = Array(quick.channel(.zero).dropFirst(4_000).prefix(16_000))
            #expect(abs(Self.level(middle) - Self.level(sound.channel(.zero))) < 0.05)
        }

        @Test func `a speed that is not positive and a missing file fail with reader`() throws {
            let (_, path) = try Self.written()
            for speed in [0, -1, -Double.infinity] {
                #expect {
                    try Signal<Float>(decoding: path, rate: Self.rate, faster: speed)
                } throws: { error in
                    guard case .reader = error as? Sound.Decoding.Error else { return false }
                    return true
                }
            }
            let missing = try #require(path.parent) / "none.wav"
            #expect {
                try Signal<Float>(decoding: missing, rate: Self.rate)
            } throws: { error in
                guard case .reader = error as? Sound.Decoding.Error else { return false }
                return true
            }
        }
    }
#endif
