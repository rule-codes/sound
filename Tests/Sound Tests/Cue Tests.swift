import Sound
import Testing

@Suite struct `Cue Tests` {
    static func rate() throws -> Rate { try Rate(1000) }

    static func milliseconds(_ numerator: Int, over denominator: Int = 1) throws -> Rational {
        try Rational(numerator: numerator, denominator: 1000 * denominator)
    }

    @Test func `a sheet of cues lays each stretch from its source at its gain, and nothing for a cue too short`() throws {
        let rate = try Self.rate()
        let ramp = try Signal<Float>(rate: rate, channels: [(0..<200).map(Float.init), (0..<200).map(Float.init)])
        let laid = try Signal<Float>.laid(
            [
                Sound.Cue(of: "ramp", at: try Self.milliseconds(100), from: try Self.milliseconds(50), length: try Self.milliseconds(100), rise: 0, fall: 0, gain: 2),
                Sound.Cue(of: "ramp", at: 0, from: 0, length: try Self.milliseconds(50), rise: 0, fall: 0, gain: 1),
                Sound.Cue(of: "none", at: 0, from: 0, length: 1, rise: 0, fall: 0, gain: 1),
            ],
            of: ["ramp": ramp],
            rate: rate,
            count: 300
        )
        #expect(laid.count == 300)
        #expect(try laid.channel(0)[99] == 0 && laid.channel(0)[100] == 100 && laid.channel(0)[199] == 298 && laid.channel(0)[200] == 0)
    }

    @Test func `a cue enters on the tick nearest its instant, the later of two as near`() throws {
        let rate = try Self.rate()
        let ramp = try Signal<Float>(rate: rate, channels: [(1...100).map(Float.init), (1...100).map(Float.init)])
        let laid = try Signal<Float>.laid(
            [Sound.Cue(of: "ramp", at: try Self.milliseconds(201, over: 2), from: 0, length: try Self.milliseconds(60), rise: 0, fall: 0, gain: 1)],
            of: ["ramp": ramp],
            rate: rate,
            count: 200
        )
        #expect(try laid.channel(0)[100] == 0 && laid.channel(0)[101] == 1 && laid.channel(0)[160] == 60 && laid.channel(0)[161] == 0)
    }

    @Test func `a sheet is cut to its length, and a source of one channel is laid on both`() throws {
        let rate = try Self.rate()
        let ramp = try Signal<Float>(rate: rate, channels: [(1...100).map(Float.init)])
        let laid = try Signal<Float>.laid(
            [Sound.Cue(of: "ramp", at: try Self.milliseconds(150), from: 0, length: try Self.milliseconds(100), rise: 0, fall: 0, gain: 1)],
            of: ["ramp": ramp],
            rate: rate,
            count: 200
        )
        #expect(laid.count == 200 && laid.channels == 2)
        #expect(try laid.channel(0)[150] == 1 && laid.channel(1)[150] == 1 && laid.channel(0)[199] == 50 && laid.channel(1)[199] == 50)
    }

    @Test func `a cue that starts past the end of its source lays nothing, however late it enters`() throws {
        let rate = try Self.rate()
        let ramp = try Signal<Float>(rate: rate, channels: [(1...100).map(Float.init)])
        let laid = try Signal<Float>.laid(
            [Sound.Cue(of: "ramp", at: try Self.milliseconds(.max), from: try Self.milliseconds(100), length: try Self.milliseconds(100), rise: 0, fall: 0, gain: 1)],
            of: ["ramp": ramp],
            rate: rate,
            count: 200
        )
        #expect(try laid == Signal<Float>.silence(rate: rate, channels: 2, count: 200))
    }

    @Test func `stretches of a sound are joined end to end, each from the tick nearest its bounds, and empty ones left out`() throws {
        let rate = try Self.rate()
        let ramp = try Signal<Float>(rate: rate, channels: [(0..<100).map(Float.init)])
        let spliced = try ramp.spliced([
            try Self.milliseconds(10)..<Self.milliseconds(20),
            try Self.milliseconds(50)..<Self.milliseconds(50),
            try Self.milliseconds(90)..<Self.milliseconds(200),
        ])
        #expect(spliced.channels == 1)
        #expect(try spliced.channel(0) == (10..<20).map(Float.init) + (90..<100).map(Float.init))
    }
}
