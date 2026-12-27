#if Path && canImport(AVFoundation)
    import AVFoundation
    public import Path
    import Path_Foundation_Integration
    public import Sound

    extension Signal where Sample == Float {
        public init(decoding path: Path, rate: Rate, faster: Double = 1) throws(Sound.Decoding.Error) {
            guard (1.0 / 32...32).contains(faster) else { throw .reader("a sound plays at a speed from 1/32 to 32, not \(faster)") }
            let url = URL(path)
            let channels = try Self.rendered(url, hertz: rate.frequency.approximation(as: Double.self), faster: faster)
            do throws(Signal<Float>.Error) {
                try self.init(rate: rate, channels: [channels.left, channels.right])
            } catch {
                throw .reader("\(url.lastPathComponent): \(error)")
            }
        }

        static func rendered(_ url: URL, hertz: Double, faster: Double) throws(Sound.Decoding.Error) -> (left: [Float], right: [Float]) {
            // swift-linter:disable:next do throws for typed catch
            // REASON: AVAudioFile and AVAudioEngine throw untyped; their errors become Error.reader.
            do {
                let file = try AVAudioFile(forReading: url)
                let engine = AVAudioEngine()
                let player = AVAudioPlayerNode()
                let pitch = AVAudioUnitTimePitch()
                pitch.rate = Float(faster)
                pitch.overlap = 32
                engine.attach(player)
                engine.attach(pitch)
                try engine.connectNode(player, to: pitch, format: file.processingFormat)
                try engine.connectNode(pitch, to: engine.mainMixerNode, format: file.processingFormat)
                guard let format = AVAudioFormat(standardFormatWithSampleRate: hertz, channels: 2) else {
                    throw Sound.Decoding.Error.reader("no stereo format at \(hertz) Hz")
                }
                try engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 4096)
                try engine.start()
                defer { engine.stop() }
                player.scheduleFile(file, at: nil)
                try player.playAudio()
                let ticks = Double(file.length) / file.processingFormat.sampleRate / faster * hertz
                guard let total = Int(exactly: ticks.rounded(.towardZero)) else {
                    throw Sound.Decoding.Error.reader("\(url.lastPathComponent) is too long to decode at \(hertz) Hz")
                }
                guard let buffer = AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: 4096) else {
                    throw Sound.Decoding.Error.reader("no buffer for \(url.lastPathComponent)")
                }
                var left: [Float] = []
                var right: [Float] = []
                left.reserveCapacity(total)
                right.reserveCapacity(total)
                while left.count < total {
                    let status = try engine.renderOffline(AVAudioFrameCount(Swift.min(4096, total - left.count)), to: buffer)
                    guard status == .success, let channels = unsafe buffer.floatChannelData else { break }
                    let count = Int(buffer.frameLength)
                    unsafe left += UnsafeBufferPointer(start: channels[0], count: count)
                    unsafe right += UnsafeBufferPointer(start: channels[1], count: count)
                }
                return (left, right)
            } catch let failure as Sound.Decoding.Error {
                throw failure
            } catch {
                throw .reader("\(url.lastPathComponent): \(error)")
            }
        }
    }
#endif
