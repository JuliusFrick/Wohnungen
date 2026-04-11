// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TrainTracker",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .executable(
            name: "TrainTracker",
            targets: ["TrainTracker"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "TrainTracker",
            path: "Sources/TrainTracker",
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency")
            ]
        )
    ]
)
