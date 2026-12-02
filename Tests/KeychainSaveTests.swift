#if os(macOS)

import Foundation
import Security
import Testing
@testable import SwanKeychain

struct KeychainSaveTests {
    @Test
    func renamingMissingAccountReturnsSecurityError() async throws {
        let service = Keychain.Service(id: "SwanKeychainTests.\(UUID())")
        var item = try await service.obtainPassword(account: "missing")

        await #expect(throws: Keychain.Error.security(errSecItemNotFound)) {
            try await item.change(account: "renamed")
        }
        #expect(item.account == "missing")
        try await service.delete(account: "missing")
    }

    @Test
    func rawDataRoundTripsWithoutTextDecoding() async throws {
        let service = Keychain.Service(id: "SwanKeychainTests.\(UUID())")
        let account = "test-account"
        let query = service.makeQuery(account: account)
        defer { SecItemDelete(query.CF) }

        #expect(try await service.fetchData(account: account) == nil)

        let bytes = Data([0x00, 0xFF, 0xFE])
        try await service.save(account: account, data: bytes)
        #expect(try await service.fetchData(account: account) == bytes)
        await #expect(throws: Keychain.Error.genericPasswordParsingError) {
            try await service.fetchPassword(account: account)
        }

        try await service.save(account: account, data: Data())
        let emptyData = try await service.fetchData(account: account)
        #expect(emptyData == Data())
    }

    @Test
    func codableValuesUseJSONAndPropagateDecodingErrors() async throws {
        let service = Keychain.Service(id: "SwanKeychainTests.\(UUID())")
        let account = "test-account"
        let query = service.makeQuery(account: account)
        defer { SecItemDelete(query.CF) }

        #expect(try await service.fetchValue(Credential.self, account: account) == nil)

        let credential = Credential(accountName: "test-user")
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        try await service.save(account: account, value: credential, encoder: encoder)
        #expect(try await service.fetchValue(Credential.self, account: account, decoder: decoder) == credential)
        #expect(try await service.fetchData(account: account) == encoder.encode(credential))

        try await service.save(account: account, data: Data([0xFF]))
        await #expect(throws: DecodingError.self) {
            try await service.fetchValue(Credential.self, account: account, decoder: decoder)
        }
    }

    private struct Credential: Codable, Equatable {
        let accountName: String
    }

    @Test
    func saveReplacesNonUTF8Data() async throws {
        let service = Keychain.Service(id: "SwanKeychainTests.\(UUID())")
        let account = "test-account"
        let query = service.makeQuery(account: account)
        defer { SecItemDelete(query.CF) }

        var item = query
        item[kSecValueData] = Data([0xFF, 0xFE])
        try #require(SecItemAdd(item.CF, nil) == errSecSuccess)

        try await service.save(account: account, password: "replacement")
        #expect(try await service.fetchPassword(account: account) == "replacement")
    }

    @Test
    func concurrentSavesToNewAccountSucceed() async throws {
        let service = Keychain.Service(id: "SwanKeychainTests.\(UUID())")
        let account = "test-account"
        let query = service.makeQuery(account: account)
        defer { SecItemDelete(query.CF) }

        let passwords = (0..<8).map { "value-\($0)" }
        try await withThrowingTaskGroup(of: Void.self) { group in
            for password in passwords {
                group.addTask { try await service.save(account: account, password: password) }
            }
            try await group.waitForAll()
        }

        let stored = try #require(try await service.fetchPassword(account: account))
        #expect(passwords.contains(stored))
    }
}

#endif
