// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "sound",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Sound", targets: ["Sound"]),
        .library(name: "Sound File", targets: ["Sound File"]),
        .library(name: "Sound AVFoundation", targets: ["Sound AVFoundation"]),
    ],
    traits: [
        .trait(name: "File", description: "Sound File: a sound kept in a WAVE file through swift-file-system"),
        .trait(name: "Path", description: "Sound AVFoundation: any sound file AVFoundation reads, decoded into a signal; brings swift-path in for the path"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/signal", branch: "main"),
        .package(url: "https://github.com/rule-codes/microsoft-riff", branch: "main"),
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
    ],
    targets: [
        .target(
            name: "Sound",
            dependencies: [
                .product(name: "Signal", package: "signal"),
                .product(name: "Microsoft RIFF", package: "microsoft-riff"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Numeric", package: "numeric"),
            ]
        ),
        .target(
            name: "Sound File",
            dependencies: [
                .target(name: "Sound"),
                .product(name: "Microsoft RIFF", package: "microsoft-riff", condition: .when(traits: ["File"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["File"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["File"])),
            ]
        ),
        .target(
            name: "Sound AVFoundation",
            dependencies: [
                .target(name: "Sound"),
                .product(name: "Path", package: "path", condition: .when(traits: ["Path"])),
                .product(name: "Path Foundation Integration", package: "path", condition: .when(traits: ["Path"])),
            ]
        ),
        .testTarget(
            name: "Sound Tests",
            dependencies: [
                .target(name: "Sound"),
                .product(name: "Microsoft RIFF", package: "microsoft-riff"),
                .product(name: "Signal", package: "signal"),
            ]
        ),
        .testTarget(
            name: "Sound File Tests",
            dependencies: [
                .target(name: "Sound"),
                .target(name: "Sound File"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["File"])),
            ]
        ),
        .testTarget(
            name: "Sound AVFoundation Tests",
            dependencies: [
                .target(name: "Sound"),
                .target(name: "Sound File"),
                .target(name: "Sound AVFoundation"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["File"])),
                .product(name: "Numeric", package: "numeric"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
