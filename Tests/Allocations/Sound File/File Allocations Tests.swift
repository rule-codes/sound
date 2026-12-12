#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import File_System
    import Signal
    import Sound
    import Sound_File
    import Testing

    extension Allocations {
        static let fileSound: Signal<Float> = try! Signal<Float>(rate: try! Rate(1000), channels: 1, samples: [0.5, -0.25, 0.1])
        static let filePath: File.Path = {
            let directory = try! File.Path.Temporary.deterministic(prefix: "sound-allocations-", key: "count", suffix: "")
            try! File.Directory(directory).create.recursive()
            let path = directory / "sound.wav"
            try! fileSound.write(to: path)
            return path
        }()

        @Test
        func `a signal read from a WAVE file`() {
            Self.record("Signal.init(reading:)", expected: 16) {
                Benchmark.consume(try? Signal<Float>(reading: Self.filePath))
            }
        }

        @Test
        func `a signal written to a WAVE file`() {
            Self.record("Signal.write(to:as:)", expected: 17) {
                Benchmark.consume(try? Self.fileSound.write(to: Self.filePath))
            }
        }
    }
#endif
