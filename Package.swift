// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "segment",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Segment", targets: ["Segment"])],
    traits: [
        .trait(name: "Affine", description: "Affine integration"),
        .trait(name: "Point", description: "Segments of points in space"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/compiler", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main", traits: [.trait(name: "Affine", condition: .when(traits: ["Affine"]))]),
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/line", branch: "main", traits: [.trait(name: "Point", condition: .when(traits: ["Point"]))]),
        .package(url: "https://github.com/rule-codes/magnitude", branch: "main"),
        .package(url: "https://github.com/rule-codes/translation", branch: "main", traits: [.trait(name: "Affine", condition: .when(traits: ["Affine"]))]),
        .package(url: "https://github.com/rule-codes/displacement", branch: "main"),
        .package(url: "https://github.com/rule-codes/coordinate", branch: "main", traits: [.trait(name: "Tagged", condition: .when(traits: ["Affine"]))]),
        .package(
            url: "https://github.com/rule-codes/affine",
            branch: "main",
            traits: [.trait(name: "Tagged", condition: .when(traits: ["Affine"])), .trait(name: "Vector", condition: .when(traits: ["Affine"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/point",
            branch: "main",
            traits: [.trait(name: "Tagged", condition: .when(traits: ["Affine"])), .trait(name: "Affine", condition: .when(traits: ["Affine"]))]
        ),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .testTarget(
            name: "Segment Integration Tests",
            dependencies: [
                .target(name: "Segment"),
                .product(name: "Affine", package: "affine", condition: .when(traits: ["Affine"])),
                .product(name: "Clock", package: "clock", condition: .when(traits: ["Affine"])),
                .product(name: "Coordinate", package: "coordinate", condition: .when(traits: ["Affine"])),
                .product(name: "Displacement", package: "displacement", condition: .when(traits: ["Affine"])),
                .product(name: "Point", package: "point"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time", condition: .when(traits: ["Affine"])),
                .product(name: "Translation", package: "translation", condition: .when(traits: ["Affine"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Affine"])),
                .product(name: "Compiler Test Support", package: "compiler", condition: .when(traits: ["Affine"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Affine"])),
            ],
            path: "Tests/Segment Integration Tests"
        ),
        .target(
            name: "Segment",
            dependencies: [
                .product(name: "Affine", package: "affine", condition: .when(traits: ["Affine"])),
                .product(name: "Line", package: "line", condition: .when(traits: ["Point"])),
                .product(name: "Magnitude", package: "magnitude", condition: .when(traits: ["Point"])),
                .product(name: "Point", package: "point", condition: .when(traits: ["Point"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Point"])),
            ]
        ),
        .testTarget(
            name: "Segment Tests",
            dependencies: [
                .target(name: "Segment"),
                .product(name: "Point", package: "point"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Magnitude", package: "magnitude", condition: .when(traits: ["Point"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Point"])),
                .product(name: "Random", package: "random", condition: .when(traits: ["Point"])),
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
