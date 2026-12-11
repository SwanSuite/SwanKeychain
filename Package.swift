// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SwanKeychain",
    platforms: [
        .macOS(.v10_15),
        .iOS(.v13),
        .tvOS(.v13),
        .watchOS(.v6)
    ],
    products: [
        .library(name: "SwanKeychain", targets: ["SwanKeychain"])
    ],
    dependencies: [
        .package(url: "https://github.com/SwanSuite/SwanCore", from: "1.2.0")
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
