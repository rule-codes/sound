#if Decoding && canImport(AVFoundation)
    public import Sound

    extension Sound.Decoding {
        /// Why a sound file could not be decoded.
        public enum Error: Swift.Error, Hashable, Sendable {
            /// AVFoundation could not read or render the file, or the speed was not positive, with the reason.
            case reader(Swift.String)
        }
    }
#endif
