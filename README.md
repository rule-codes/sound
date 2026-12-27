# sound

Use this package when you hold recorded sound as a Signal<Float> of signal, full scale at 1, and need it kept, read or edited: as a WAVE file, or as stretches of recordings laid on a film.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/sound", branch: "main")`
- `.product(name: "Sound", package: "sound")`
- `.product(name: "Sound File", package: "sound")`, which needs `traits: ["File"]` on the `.package` line
- `.product(name: "Sound AVFoundation", package: "sound")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Sound` (library)
- `Sound File` (library)
- `Sound AVFoundation` (library)

## Traits

- `File`
- `Path`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Sound

- `Sound` (enum)
- `Sound.Cue` (struct)
- `Sound.Error` (enum)
- `Sound.Form` (enum)

### Sound_File

- `Sound.File` (enum)
- `Sound.File.Error` (enum)
