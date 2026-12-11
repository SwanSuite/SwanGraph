// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SwanGraph",
    platforms: [
        .macOS(.v10_15),
        .iOS(.v13),
        .tvOS(.v13),
        .watchOS(.v6)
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
