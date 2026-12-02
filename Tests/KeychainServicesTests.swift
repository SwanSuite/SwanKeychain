//
//  KeychainServicesTests.swift
//  SwanKit
//
//  Created by Stanislav Pletnev on 2026-07-17.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import Foundation
import Security
@testable import SwanKeychain

@Suite("Keychain Pure Logic Specifications Suite")
struct KeychainServicesTests {

    // MARK: - 1. Query Dictionary Blueprint Generation Tests

    @Test("Keychain: Verify that makeQuery maps attributes properly into the CFDictionary architecture")
    func testQueryGenerationMapping() {
        let serviceId = "io.swankit.auth.service"
        let accessGroup = "A1B2C3D4E5.shared.group"
        let accountName = "developer_test_account"

        let service = Keychain.Service(id: serviceId, accessGroup: accessGroup)

        // Act: Generate the base query mapping blueprint without calling Apple Security APIs
        let query = service.makeQuery(account: accountName, secClass: .genericPassword)

        let extractedService: String? = query[kSecAttrService]
        let extractedGroup: String? = query[kSecAttrAccessGroup]
        let extractedAccount: String? = query[kSecAttrAccount]
        let extractedClass: String? = query[kSecClass]

        // Assert: Verify our custom subscript extracted correct raw values matching standard keys
        #expect(extractedService == serviceId)
        #expect(extractedGroup == accessGroup)
        #expect(extractedAccount == accountName)
        #expect(extractedClass as CFString? == kSecClassGenericPassword)
#if os(macOS)
        #expect(query[kSecUseDataProtectionKeychain] == true)
#endif
    }

    @Test
    func queryWithoutAccessGroupOmitsGroupFilter() {
        let query = Keychain.Service(id: "io.swankit.stub").makeQuery()
        #expect(query[kSecAttrAccessGroup as String] == nil)
#if os(macOS)
        #expect(query[kSecUseDataProtectionKeychain as String] == nil)
#endif
    }

    @Test
    func synchronizationIsOptIn() {
        let local = Keychain.Service(id: "io.swankit.stub")
        let synced = Keychain.Service(id: local.id, synchronizable: true)

        #expect(local.makeQuery()[kSecAttrSynchronizable as String] == nil)
        #expect(synced.makeQuery()[kSecAttrSynchronizable] == true)
    }

    @Test
    func accessibilityOnlyAppliesToAddQueries() {
        let defaultService = Keychain.Service(id: "io.swankit.stub")
        let defaultAddQuery = defaultService.makeAddQuery(account: "test", password: Data())
        #expect(defaultAddQuery[kSecAttrAccessible as String] == nil)

        let service = Keychain.Service(
            id: defaultService.id,
            synchronizable: true,
            accessibility: .afterFirstUnlock
        )
        let lookup = service.makeQuery(account: "test")
        let add = service.makeAddQuery(account: "test", password: Data([0x00]))
        let accessibility: String? = add[kSecAttrAccessible]

        #expect(lookup[kSecAttrAccessible as String] == nil)
        #expect(accessibility == kSecAttrAccessibleAfterFirstUnlock as String)
        #expect(add[kSecAttrSynchronizable] == true)
#if os(macOS)
        #expect(lookup[kSecUseDataProtectionKeychain] == true)
        #expect(add[kSecUseDataProtectionKeychain] == true)
#endif
    }

    @Test
    func accessibilityRoundTripsSupportedSecurityValues() {
        let pairs: [(Keychain.Accessibility, CFString)] = [
            (.whenUnlocked, kSecAttrAccessibleWhenUnlocked),
            (.afterFirstUnlock, kSecAttrAccessibleAfterFirstUnlock),
            (.whenUnlockedThisDeviceOnly, kSecAttrAccessibleWhenUnlockedThisDeviceOnly),
            (.afterFirstUnlockThisDeviceOnly, kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly),
            (.whenPasscodeSetThisDeviceOnly, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly)
        ]
        for (accessibility, rawValue) in pairs {
            #expect(accessibility.rawValue == rawValue)
            #expect(Keychain.Accessibility(rawValue: rawValue) == accessibility)
        }
        #expect(Keychain.Accessibility(rawValue: "unsupported" as CFString) == nil)
    }

    @Test(arguments: [
        Keychain.Accessibility.whenUnlockedThisDeviceOnly,
        .afterFirstUnlockThisDeviceOnly,
        .whenPasscodeSetThisDeviceOnly
    ])
    func saveRejectsDeviceOnlyAccessibilityWithSynchronization(accessibility: Keychain.Accessibility) async {
        let service = Keychain.Service(
            id: "io.swankit.stub",
            synchronizable: true,
            accessibility: accessibility
        )
        await #expect(throws: Keychain.Error.incompatibleAccessibilityWithSynchronization) {
            try await service.save(account: "test", password: "value")
        }
    }

    // MARK: - 2. Metadata Dictionary Parsing Tests

    @Test("Keychain: Verify mapAccount extracts identifier strings and throws on missing attributes")
    func testAccountMappingLogic() throws {
        let service = Keychain.Service(id: "io.swankit.stub")
        let targetAccount = "standalone_user_node"

        // Scenario A: Valid payload dictionary containing correct account identifier
        var validPayload = Keychain.QueryData()
        validPayload[kSecAttrAccount] = targetAccount as AnyObject

        let extractedAccount = try service.mapAccount(data: validPayload)
        #expect(extractedAccount == targetAccount)

        // Scenario B: Corrupted payload dictionary missing the required key
        let corruptedPayload = Keychain.QueryData()

        #expect(throws: Keychain.Error.genericPasswordParsingError) {
            try service.mapAccount(data: corruptedPayload)
        }
    }

    // MARK: - 3. Plaintext Encoding Safety Tests

    @Test("Keychain: Verify internal string serialization encoding pipeline transforms into UTF8 bytes")
    func testPasswordEncodingPipeline() throws {
        let service = Keychain.Service(id: "io.swankit.stub")
        let secretString = "volatile_framework_secret_token_123"

        // Act
        let encodedData = try service.encode(secretString)

        // Assert
        #expect(encodedData.count > 0)
        #expect(String(data: encodedData, encoding: .utf8) == secretString)
    }
}
