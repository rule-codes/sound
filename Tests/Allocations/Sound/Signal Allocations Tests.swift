#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Microsoft_RIFF
    import Rational
    import Signal
    import Sound
    import Testing

    extension Allocations {
        static let soundRate: Rate = try! Rate(1000)
        static let soundRamp: Signal<Float> = try! Signal<Float>(
            rate: soundRate,
            channels: [(0..<200).map(Float.init), (0..<200).map(Float.init)]
        )
        static let soundWave: Microsoft.RIFF.WAVE = try! Microsoft.RIFF.WAVE(rate: 1000, channels: 1, floats: [0.5, -0.25, 0.1])
        static let soundTenth: Rational = try! Rational(numerator: 1, denominator: 10)
        static let soundZero: Rational = 0
        static let soundGain: Signal<Float>.Gain = 1
        static let soundCues: [Sound.Cue<String>] = [
            Sound.Cue(of: "ramp", at: soundTenth, from: 0, length: soundTenth, rise: 0, fall: 0, gain: 1)
        ]
        static let soundSources: [String: Signal<Float>] = ["ramp": soundRamp]
        static let soundStretches: [Range<Rational>] = [0..<soundTenth]

        @Test
        func `a cue keeps its instants and gain`() {
            Self.record("Sound.Cue.init(of:at:from:length:rise:fall:gain:)", expected: 0) {
                let zero = Self.soundZero
                let tenth = Self.soundTenth
                let cue = Sound.Cue(of: 1, at: tenth, from: zero, length: tenth, rise: zero, fall: zero, gain: Self.soundGain)
                Benchmark.consume(cue)
            }
        }

        @Test
        func `a signal read from a WAVE of three floats`() {
            Self.record("Signal.init(_:)", expected: 8) {
                Benchmark.consume(try? Signal<Float>(Self.soundWave))
            }
        }

        @Test
        func `a WAVE made from a signal`() {
            Self.record("Microsoft.RIFF.WAVE.init(_:as:)", expected: 2) {
                Benchmark.consume(try? Microsoft.RIFF.WAVE(Self.soundRamp, as: .float))
            }
        }

        @Test
        func `a signal spliced from one stretch`() {
            Self.record("Signal.spliced(_:)", expected: 51) {
                Benchmark.consume(try? Self.soundRamp.spliced(Self.soundStretches))
            }
        }

        @Test
        func `a signal laid from one cue`() {
            Self.record("Signal.laid(_:of:rate:count:)", expected: 140) {
                Benchmark.consume(try? Signal<Float>.laid(Self.soundCues, of: Self.soundSources, rate: Self.soundRate, count: 300))
            }
        }
    }
#endif
