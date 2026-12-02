#if os(macOS)

import Foundation
import Security
import Testing
@testable import SwanKeychain

struct KeychainSaveTests {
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
