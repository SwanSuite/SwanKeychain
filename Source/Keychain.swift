//
//  Keychain.swift
//  SwanKit
//
//  Created by Stanislav Pletnev on 2026-07-16.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Foundation

/// A thread-safe, high-performance cryptography namespace providing an abstraction layer over Apple's Security Keychain services.
public struct Keychain: Sendable {

    /// An isolated configuration profile container representing a specific Keychain Service domain identity.
    ///
    /// `Service` encapsulates sub-routing credentials (such as service identifier strings and access groups),
    /// exposing safe asynchronous mutators to look up, write, list, or erase secure passwords.
    ///
    /// ### Swift 6 Concurrency Semantics
    /// Structurally immutable and fully conforms to `Sendable`. Safe for concurrent task cross-isolation context access.
    public struct Service: Sendable {

        /// The primary service identifier token bound to this domain sub-routing environment (maps onto `kSecAttrService`).
        public let id: String

        /// The Keychain access group used for all operations on this service.
        ///
        /// The app must have an entitlement for an explicit group. On macOS, specifying a group
        /// selects the Data Protection Keychain.
        ///
        /// With `nil`, new items use the system's default group where access groups apply.
        /// Lookups, updates, and deletions can match items in any group the app can access.
        /// Specify a group to limit all operations to that group.
        public let accessGroup: String?

        /// Whether this service uses items synchronized through iCloud Keychain.
        ///
        /// Synchronization requires iCloud Keychain on each device. tvOS accepts this
        /// setting, but does not synchronize app Keychain items through iCloud.
        public let synchronizable: Bool

        /// Creates a service that can opt in to iCloud Keychain synchronization.
        ///
        /// - Parameters:
        ///   - id: The Keychain service identifier.
        ///   - accessGroup: A Keychain access group the app can use. Defaults to `nil`.
        ///   - synchronizable: Whether operations should target synchronizable items. Defaults to `false`.
        public init(id: String, accessGroup: String? = nil, synchronizable: Bool = false) {
            self.id = id
            self.accessGroup = accessGroup
            self.synchronizable = synchronizable
        }
    }
}
