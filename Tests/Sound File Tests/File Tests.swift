#if File
    import File_System
    import Sound
    import Sound_File
    import Testing

    @Suite struct `File Tests` {
        static func directory() throws -> File.Path {
            let path = try File.Path.Temporary.deterministic(prefix: "sound-", key: Swift.String(UInt64.random(in: 0...UInt64.max)), suffix: "")
            try File.Directory(path).create.recursive()
            return path
        }

        static func names(in directory: File.Path) throws -> [Swift.String] {
            try File.Directory.Contents.names(at: File.Directory(directory)).compactMap { name in Swift.String(name) }.sorted()
        }

        static func stereo() throws -> Signal<Float> {
            try Signal(rate: try Rate(Integer(48_000)), channels: 2, count: 24_000) { tick, channel in
                let share = Float(Int(bitPattern: tick)) / 24_000
                return channel == .zero ? share * 2 - 1 : 0.9 - share * 1.7
            }
        }

        @Test func `a sound written to a file and read back is the sound, each sample within one step of 24 bits`() throws {
            let sound = try Self.stereo()
            let directory = try Self.directory()
            let path = directory / "sound.wav"
            try sound.write(to: path)
            let read = try Signal<Float>(reading: path)
            #expect(read.rate == sound.rate && read.channels == 2 && read.count == sound.count)
            let step = Float(1) / Float(1 << 23)
            #expect(zip(read.samples, sound.samples).allSatisfy { abs($0 - $1) <= step })
            #expect(try Self.names(in: directory) == ["sound.wav"])
        }

        @Test func `writing replaces a file there`() throws {
            let directory = try Self.directory()
            let path = directory / "sound.wav"
            try File(path).write.atomic(contentsOf: [Byte(bitPattern: 1)])
            let sound = try Self.stereo()
            try sound.write(to: path, as: .float)
            #expect(try Signal<Float>(reading: path) == sound)
            #expect(try Self.names(in: directory) == ["sound.wav"])
        }

        @Test func `a path that cannot be read fails with unreadable`() throws {
            let path = try Self.directory() / "none.wav"
            #expect {
                try Signal<Float>(reading: path)
            } throws: { error in
                guard case .unreadable = error as? Sound.File.Error else { return false }
                return true
            }
        }

        @Test func `a path that cannot be written fails with unwritable`() throws {
            let sound = try Self.stereo()
            let path = try Self.directory() / "none" / "sound.wav"
            #expect {
                try sound.write(to: path)
            } throws: { error in
                guard case .unwritable = error as? Sound.File.Error else { return false }
                return true
            }
        }

        @Test func `a sound no WAVE can hold fails with sound, and no file is written`() throws {
            let directory = try Self.directory()
            let sound = try Self.stereo()
            #expect(throws: Sound.File.Error.sound(.encoding(.integer, bits: 12))) { try sound.write(to: directory / "sound.wav", as: .whole(bits: 12)) }
            #expect(try Self.names(in: directory) == [])
        }

        @Test func `a WAVE of an encoding that is no sound fails with sound`() throws {
            let path = try Self.directory() / "other.wav"
            let other = Microsoft.RIFF.WAVE(format: .init(encoding: .other(2), channels: 1, rate: 44_100, bits: 4), data: [Byte(bitPattern: 0)])
            try File(path).write.atomic(contentsOf: try other.serialize())
            #expect(throws: Sound.File.Error.sound(.encoding(.other(2), bits: 4))) { try Signal<Float>(reading: path) }
        }

        @Test func `bytes that are not RIFF fail with riff`() throws {
            let path = try Self.directory() / "text.wav"
            try File(path).write.atomic("not a sound file")
            #expect(throws: Sound.File.Error.riff(.signature)) { try Signal<Float>(reading: path) }
        }

        @Test func `a RIFF form that is not WAVE fails with sound`() throws {
            let path = try Self.directory() / "other.riff"
            try File(path).write.atomic(contentsOf: try Microsoft.RIFF.serialize(Microsoft.RIFF.Form(type: try #require(Microsoft.RIFF.Identifier("AVI ")), chunks: [])))
            #expect(throws: Sound.File.Error.sound(.wave(.form))) { try Signal<Float>(reading: path) }
        }
    }
#endif
