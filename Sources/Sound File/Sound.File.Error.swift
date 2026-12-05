#if File
    public import Microsoft_RIFF
    public import Sound

    extension Sound.File {
        /// Why a sound file could not be read or written.
        public enum Error: Swift.Error, Hashable, Sendable {
            /// The file could not be read, with the file system's reason.
            case unreadable(Swift.String)
            /// The file could not be written, with the file system's reason.
            case unwritable(Swift.String)
            /// The bytes are not a RIFF form, or the form is too long for one.
            case riff(Microsoft.RIFF.Error)
            /// The form is not a sound this package reads, or the sound cannot be written as one.
            case sound(Sound.Error)
        }
    }
#endif
