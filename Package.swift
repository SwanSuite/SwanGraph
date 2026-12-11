// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SwanGraph",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
        .tvOS(.v16),
        .watchOS(.v9)
    ],
    products: [
        .library(name: "SwanGraph", targets: ["SwanGraph"])
    ],
    targets: [
        .target(
            name: "SwanGraph",
            path: "Sources"
        ),
        .testTarget(
            name: "SwanGraphTests",
            dependencies: ["SwanGraph"],
            path: "Tests"
        )
    ]
)
