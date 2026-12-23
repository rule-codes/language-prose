// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "language-prose",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Language Prose", targets: ["Language Prose"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/language", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main"),
        .package(url: "https://github.com/rule-codes/source", branch: "main"),
        .package(url: "https://github.com/rule-codes/diagnostic", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-639", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/slug", branch: "main"),
        .package(url: "https://github.com/rule-codes/unicode-cldr", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-bcp-47", branch: "main"),
    ],
    targets: [
        .target(
            name: "Language Prose",
            dependencies: [
                .product(name: "Language", package: "language"),
                .product(name: "Text", package: "text"),
                .product(name: "Source", package: "source"),
                .product(name: "Diagnostic", package: "diagnostic"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "ISO 639", package: "iso-639"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "Slug", package: "slug"),
                .product(name: "Unicode CLDR", package: "unicode-cldr"),
                .product(name: "IETF BCP 47", package: "ietf-bcp-47"),
            ]
        ),
        .testTarget(
            name: "Language Prose Tests",
            dependencies: [
                .target(name: "Language Prose"),
                .product(name: "Diagnostic", package: "diagnostic"),
                .product(name: "ISO 639", package: "iso-639"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "Source", package: "source"),
                .product(name: "Text", package: "text"),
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
