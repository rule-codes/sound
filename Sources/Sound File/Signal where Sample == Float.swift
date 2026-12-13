#if File
    import File_System
    public import Path
    public import Sound

    extension Signal where Sample == Float {
        public init(reading path: Path) throws(Sound.File.Error) {
            let bytes: [Byte]
            do throws(File.System.Read.Full.Error) {
                bytes = try File(path).read.bytes()
            } catch {
                throw .unreadable(Swift.String(describing: error))
            }
            let form: Microsoft.RIFF.Form
            do throws(Microsoft.RIFF.Error) {
                form = try Microsoft.RIFF.parse(bytes)
            } catch {
                throw .riff(error)
            }
            let wave: Microsoft.RIFF.WAVE
            do throws(Microsoft.RIFF.WAVE.Error) {
                wave = try Microsoft.RIFF.WAVE(form)
            } catch {
                throw .sound(.wave(error))
            }
            do throws(Sound.Error) {
                try self.init(wave)
            } catch {
                throw .sound(error)
            }
        }

        public func write(to path: Path, as form: Sound.Form = .standard) throws(Sound.File.Error) {
            let wave: Microsoft.RIFF.WAVE
            do throws(Sound.Error) {
                wave = try Microsoft.RIFF.WAVE(self, as: form)
            } catch {
                throw .sound(error)
            }
            let bytes: [Byte]
            do throws(Microsoft.RIFF.Error) {
                bytes = try wave.serialize()
            } catch {
                throw .riff(error)
            }
            do throws(File.System.Write.Atomic.Error) {
                try File(path).write.atomic(bytes.span)
            } catch {
                throw .unwritable(Swift.String(describing: error))
            }
        }
    }
#endif
