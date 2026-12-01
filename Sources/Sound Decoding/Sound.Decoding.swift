#if Decoding && canImport(AVFoundation)
    public import Sound

    extension Sound {
        /// Any sound file AVFoundation reads, decoded into a signal.
        public enum Decoding {}
    }
#endif
