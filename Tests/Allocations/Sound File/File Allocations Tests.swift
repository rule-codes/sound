#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import File_System
    import Signal
    import Sound
    import Sound_File
    import Testing

    extension Allocations {
        @Test
        func `a signal read from a WAVE file`() throws {
            let sound = try Signal<Float>(rate: try Rate(1000), channels: 1, samples: [0.5, -0.25, 0.1])
            let directory = try File.Path.Temporary.deterministic(prefix: "sound-allocations-", key: "read", suffix: "")
            try File.Directory(directory).create.recursive()
            let path = directory / "sound.wav"
            try sound.write(to: path)
            Self.record("Signal.init(reading:)", expected: 16) {
                do { Benchmark.consume(try Signal<Float>(reading: path)) } catch {}
            }
        }

        @Test
        func `a signal written to a WAVE file`() throws {
            let sound = try Signal<Float>(rate: try Rate(1000), channels: 1, samples: [0.5, -0.25, 0.1])
            let directory = try File.Path.Temporary.deterministic(prefix: "sound-allocations-", key: "write", suffix: "")
            try File.Directory(directory).create.recursive()
            let path = directory / "sound.wav"
            Self.record("Signal.write(to:as:)", expected: 17) {
                do { Benchmark.consume(try sound.write(to: path)) } catch {}
            }
        }
    }
#endif
