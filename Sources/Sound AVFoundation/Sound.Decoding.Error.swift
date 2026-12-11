#if Path && canImport(AVFoundation)
    public import Sound

    extension Sound.Decoding {
        public enum Error: Swift.Error, Hashable, Sendable {
            case reader(Swift.String)
        }
    }
#endif
