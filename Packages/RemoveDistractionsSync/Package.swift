// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RemoveDistractionsSync",
    platforms: [
        .macOS(.v14),
        .iOS(.v17),
    ],
    products: [
        .library(
            name: "RemoveDistractionsSync",
            targets: ["RemoveDistractionsSync"]
        ),
    ],
    dependencies: [
        .package(path: "../RemoveDistractionsModels"),
    ],
    targets: [
        .target(
            name: "RemoveDistractionsSync",
            dependencies: ["RemoveDistractionsModels"]
        ),
        .testTarget(
            name: "RemoveDistractionsSyncTests",
            dependencies: ["RemoveDistractionsSync", "RemoveDistractionsModels"]
        ),
    ]
)
