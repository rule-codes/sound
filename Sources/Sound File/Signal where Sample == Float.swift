#if File
    import File_System
    public import Path
    public import Sound

    extension Signal where Sample == Float {
        /// The sound in the WAVE file at a path, read whole, as `init(_:)` of a `RIFF.WAVE` reads it.
        ///
        /// A file that cannot be read fails with `.unreadable` and the file system's reason, bytes that are not a RIFF
        /// form with `.riff`, and a form that is no sound this package reads with `.sound`.
        public init(reading path: Path) throws(Sound.File.Error) {
            let bytes: [Byte]
            do throws(File.System.Read.Full.Error) {
                bytes = try File(path).read.bytes()
            } catch {
                throw .unreadable(Swift.String(describing: error))
            }
            let form: Microsoft.RIFF.Form
            do throws(RIFF.Error) {
                form = try Microsoft.RIFF.parse(bytes)
            } catch {
                throw .riff(error)
            }
            let wave: Microsoft.RIFF.WAVE
            do throws(RIFF.WAVE.Error) {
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

        /// The sound written as a WAVE file at a path, its samples as `form` says, replacing any file there, whole or not
        /// at all: the bytes go through the file system's atomic write, into a file beside the path renamed into place.
        ///
        /// A sound that cannot be written as WAVE fails with `.sound`, one too long for a RIFF form with `.riff`, and a
        /// file that cannot be written with `.unwritable` and the file system's reason.
        public func write(to path: Path, as form: Sound.Form = .standard) throws(Sound.File.Error) {
            let wave: Microsoft.RIFF.WAVE
            do throws(Sound.Error) {
                wave = try Microsoft.RIFF.WAVE(self, as: form)
            } catch {
                throw .sound(error)
            }
            let bytes: [Byte]
            do throws(RIFF.Error) {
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
