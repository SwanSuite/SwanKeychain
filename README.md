# SwanKeychain

[![Swift 6](https://img.shields.io/badge/Swift-6-52B1F4.svg)](https://www.swift.org/)
[![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-compatible-52B1F4.svg)](https://www.swift.org/documentation/package-manager/)
![Platforms](https://img.shields.io/badge/platforms-macOS_%7C_iOS_%7C_tvOS_%7C_watchOS-lightgrey.svg)
[![MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[![Русский](https://img.shields.io/badge/Language-%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-52B1F4.svg)](README.ru.md)

SwanKeychain is a Swift package for storing app secrets in Apple Keychain. It supports generic password records with UTF-8 strings, raw `Data`, JSON-encoded values, and SwanCore `Storable` models.

## Requirements

Swift 6.0 or later. macOS 10.15, iOS 13, tvOS 13, or watchOS 6 or later. The package depends on SwanCore.

## Installation

Add the package in Xcode and link the `SwanKeychain` product, or add it to your Swift package.

```swift
.package(url: "https://github.com/SwanSuite/SwanKeychain", from: "1.1.0")
```

```swift
.product(name: "SwanKeychain", package: "SwanKeychain")
```

## Usage

```swift
import SwanKeychain

let service = Keychain.Service(id: "com.example.credentials")
try await service.save(account: "session", password: token)
let savedToken = try await service.fetchPassword(account: "session")
try await service.delete(account: "session")
```

- Use `save(account:data:)` and `fetchData(account:)` for raw bytes.
- Use `save(account:value:)` and `fetchValue(_:account:)` for JSON-encoded values. You can pass a custom `JSONEncoder` or `JSONDecoder`.
- Use `save(_:)`, `fetch(_:id:)`, and `delete(_:id:)` with a SwanCore `Storable` model. Its composite key becomes the Keychain account.
- Security framework failures are available as `Keychain.Error.security(status)`.

## Access and synchronization

Synchronization is off by default. Pass `synchronizable: true` to opt in on iOS, macOS, or watchOS. tvOS stores app Keychain items locally. An explicit `accessGroup` requires the appropriate Keychain Sharing entitlement. Omitting the group uses the default group for insertion where groups apply. Other operations can match items in any group the app can access.

Set `accessibility` to control access to newly created items, for example `.afterFirstUnlockThisDeviceOnly`. Updates preserve the existing item's policy. Device-only policies cannot be combined with synchronization. On macOS, an explicit group or accessibility policy selects the Data Protection Keychain.

See the [iCloud Keychain demo](Demo/README.md) for a cross-device test using iPhone, Mac, and Apple Watch.

[MIT License](LICENSE)
