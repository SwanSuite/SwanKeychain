// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "SwanKeychain",
    platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9)],
    products: [.library(name: "SwanKeychain", targets: ["SwanKeychain"])],
    dependencies: [],
    targets: [
        .target(name: "SwanKeychain", path: "Source"),
        .testTarget(name: "SwanKeychainTests", dependencies: ["SwanKeychain"], path: "Tests")
    ]
)
