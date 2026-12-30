// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "GolfCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "GolfCore", targets: ["GolfCore"]),
    ],
    targets: [
        .target(
            name: "GolfCore",
            path: "Sources/GolfCore",
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "GolfCoreTests",
            dependencies: ["GolfCore"],
            path: "Tests/GolfCoreTests"
        ),
    ]
)
