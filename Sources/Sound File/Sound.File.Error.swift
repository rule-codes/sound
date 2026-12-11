#if File
    public import Microsoft_RIFF
    public import Sound

    extension Sound.File {
        public enum Error: Swift.Error, Hashable, Sendable {
            case unreadable(Swift.String)
            case unwritable(Swift.String)
            case riff(Microsoft.RIFF.Error)
            case sound(Sound.Error)
        }
    }
#endif
