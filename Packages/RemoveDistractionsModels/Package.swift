// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RemoveDistractionsModels",
    platforms: [
        .macOS(.v14),
        .iOS(.v17),
    ],
    products: [
        .library(
            name: "RemoveDistractionsModels",
            targets: ["RemoveDistractionsModels"]
        ),
    ],
    targets: [
        .target(
            name: "RemoveDistractionsModels"
        ),
        .testTarget(
            name: "RemoveDistractionsModelsTests",
            dependencies: ["RemoveDistractionsModels"]
        ),
    ]
)
