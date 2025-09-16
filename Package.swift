// swift-tools-version:5.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Brewlet",
    platforms: [
        .macOS("14.0")  // Minimum macOS version for all modern SwiftUI features used
    ],
    products: [
        .executable(
            name: "Brewlet",
            targets: ["Brewlet"]
        )
    ],
    dependencies: [
        // Add any external dependencies here
    ],
    targets: [
        .executableTarget(
            name: "Brewlet",
            dependencies: [],
            resources: [
                .process("Resources")
            ]
        )
    ]
)
