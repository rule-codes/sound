public import Rational
public import Signal

extension Sound {

    /// A stretch of a sound laid on a film: what it is taken from, when it enters, where in its source it starts,
    /// how long it plays, how long it rises from silence and falls to it, and its gain. Times are exact seconds;
    /// they become ticks only where the cue is laid.
    public struct Cue<Source: Hashable & Sendable>: Sendable, Hashable {
        public var source: Source
        public var at: Rational
        public var from: Rational
        public var length: Rational
        public var rise: Rational
        public var fall: Rational
        public var gain: Signal<Float>.Gain

        public init(
            of source: Source,
            at: Rational,
            from: Rational,
            length: Rational,
            rise: Rational,
            fall: Rational,
            gain: Signal<Float>.Gain
        ) {
            self.source = source
            self.at = at
            self.from = from
            self.length = length
            self.rise = rise
            self.fall = fall
            self.gain = gain
        }
    }
}

extension Signal where Sample == Float {

    public static func laid<Source>(
        _ cues: [Sound.Cue<Source>],
        of sources: [Source: Self],
        rate: Rate,
        count: Cardinal
    ) throws(Error) -> Self {
        func ticks(_ instant: Rational) -> UInt { rate.nearest(to: instant).clamped(UInt.self) }
        var laid = try Self.silence(rate: rate, channels: 2, count: count)
        for cue in cues where cue.length * 20 > 1 {
            guard let source = sources[cue.source] else { continue }
            let available = UInt(Int(bitPattern: source.count))
            let from = ticks(cue.from)
            guard from < available else { continue }
            let length = Swift.min(ticks(cue.length), available - from)
            let cut = try source.cropped(from: Ordinal(from), count: Cardinal(length))
            let stretch = try source.channels == 1 ? Self(rate: cut.rate, channels: [cut.channel(0), cut.channel(0)]) : cut
            let piece =
                stretch
                .faded(
                    in: Cardinal(Swift.min(ticks(cue.rise), length / 2)),
                    out: Cardinal(Swift.min(ticks(cue.fall), length / 2))
                )
                .scaled(by: cue.gain.value)
            laid = try laid.mixed(with: piece, at: Ordinal(ticks(cue.at)))
        }
        return try laid.cropped(from: .zero, count: count)
    }
}
