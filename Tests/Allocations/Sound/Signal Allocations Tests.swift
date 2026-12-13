#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Microsoft_RIFF
    import Rational
    import Signal
    import Sound
    import Testing

    extension Allocations {
        @Test
        func `a cue keeps its instants and gain`() throws {
            let zero: Rational = 0
            let tenth = try Rational(numerator: 1, denominator: 10)
            let gain: Signal<Float>.Gain = 1
            Self.record("Sound.Cue.init(of:at:from:length:rise:fall:gain:)", expected: 0) {
                let cue = Sound.Cue(of: 1, at: tenth, from: zero, length: tenth, rise: zero, fall: zero, gain: gain)
                Benchmark.consume(cue)
            }
        }

        @Test
        func `a signal read from a WAVE of three floats`() throws {
            let wave = try Microsoft.RIFF.WAVE(rate: 1000, channels: 1, floats: [0.5, -0.25, 0.1])
            Self.record("Signal.init(_:)", expected: 8) {
                do { Benchmark.consume(try Signal<Float>(wave)) } catch {}
            }
        }

        @Test
        func `a WAVE made from a signal`() throws {
            let ramp = try Signal<Float>(rate: try Rate(1000), channels: [(0..<200).map(Float.init), (0..<200).map(Float.init)])
            Self.record("Microsoft.RIFF.WAVE.init(_:as:)", expected: 2) {
                do { Benchmark.consume(try Microsoft.RIFF.WAVE(ramp, as: .float)) } catch {}
            }
        }

        @Test
        func `a signal spliced from one stretch`() throws {
            let ramp = try Signal<Float>(rate: try Rate(1000), channels: [(0..<200).map(Float.init), (0..<200).map(Float.init)])
            let stretches: [Range<Rational>] = [0..<(try Rational(numerator: 1, denominator: 10))]
            Self.record("Signal.spliced(_:)", expected: 51) {
                do { Benchmark.consume(try ramp.spliced(stretches)) } catch {}
            }
        }

        @Test
        func `a signal laid from one cue`() throws {
            let rate = try Rate(1000)
            let ramp = try Signal<Float>(rate: rate, channels: [(0..<200).map(Float.init), (0..<200).map(Float.init)])
            let tenth = try Rational(numerator: 1, denominator: 10)
            let cues: [Sound.Cue<String>] = [
                Sound.Cue(of: "ramp", at: tenth, from: 0, length: tenth, rise: 0, fall: 0, gain: 1)
            ]
            let sources: [String: Signal<Float>] = ["ramp": ramp]
            Self.record("Signal.laid(_:of:rate:count:)", expected: 140) {
                do { Benchmark.consume(try Signal<Float>.laid(cues, of: sources, rate: rate, count: 300)) } catch {}
            }
        }
    }
#endif
