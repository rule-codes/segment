// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "segment",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Segment", targets: ["Segment"])],
    traits: [
        .trait(name: "Affine", description: "Affine integration")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/time", branch: "main", traits: [.trait(name: "Affine", condition: .when(traits: ["Affine"]))]),
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/translation", branch: "main", traits: [.trait(name: "Affine", condition: .when(traits: ["Affine"]))]),
        .package(url: "https://github.com/rule-codes/displacement", branch: "main", traits: [.trait(name: "Tagged", condition: .when(traits: ["Affine"]))]),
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
    ],
    targets: [
        .testTarget(
            name: "Segment Temporal Integration Tests",
            dependencies: [
                .target(name: "Segment"),
                .product(name: "Clock", package: "clock"),
                .product(name: "Time", package: "time"),
                .product(name: "Affine", package: "affine"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Coordinate", package: "coordinate"),
            ],
            path: "Tests/Segment Temporal Integration Tests"
        ),
        .testTarget(
            name: "Segment Affine Tests",
            dependencies: [
                .target(name: "Segment"),
                .product(name: "Affine", package: "affine"),
                .product(name: "Point", package: "point"),
                .product(name: "Coordinate", package: "coordinate"),
                .product(name: "Displacement", package: "displacement"),
                .product(name: "Translation", package: "translation"),
                .product(name: "Vector", package: "vector"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Segment Affine Tests"
        ),
        .target(name: "Segment", dependencies: [.product(name: "Affine", package: "affine")]),
        .testTarget(
            name: "Segment Tests",
            dependencies: [
                .target(name: "Segment"),
                .product(name: "Point", package: "point"),
                .product(name: "Tagged", package: "tagged"),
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
