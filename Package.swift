// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SwanKeychain",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
        .tvOS(.v16),
        .watchOS(.v9)
    ],
    products: [
        .library(name: "SwanKeychain", targets: ["SwanKeychain"])
    ],
    dependencies: [
        .package(url: "https://github.com/SwanSuite/SwanCore", from: "1.0.0")
    ],
    targets: [
        .target(
            name: "SwanKeychain",
            dependencies: [.product(name: "SwanCore", package: "SwanCore")],
            path: "Source"
        ),
        .testTarget(
            name: "SwanKeychainTests",
            dependencies: [
                "SwanKeychain",
                .product(name: "SwanCore", package: "SwanCore")
            ],
            path: "Tests"
        )
    ]
)
