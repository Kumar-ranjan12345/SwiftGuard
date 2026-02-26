// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftGuard",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(
            name: "SwiftGuard",
            targets: ["SwiftGuard"]
        )
    ],
    targets: [
        .target(
            name: "SwiftGuard",
            dependencies: [],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "SwiftGuardTests",
            dependencies: ["SwiftGuard"]
        )
    ]
)