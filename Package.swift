// swift-tools-version:5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Brewlet",
    platforms: [
        .macOS(.v14)  // Minimum macOS version for all modern SwiftUI features used,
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
            exclude: [
                "Resources/Info.plist"
            ],
            resources: [
                .process("Resources/Assets.xcassets")
            ]
        )
    ]
)
