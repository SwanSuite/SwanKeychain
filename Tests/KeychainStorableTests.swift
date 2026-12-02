#if os(macOS)

import Foundation
import Security
import SwanCore
import SwanKeychain
import Testing

struct KeychainStorableTests {
    @Test(arguments: [false, true])
    func storageUsesCompositeKeyAndModelData(useCache: Bool) async throws {
        let service = Keychain.Service(id: "SwanKeychainStorableTests.\(UUID())")
        let cleanup: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service.id
        ]
        defer { SecItemDelete(cleanup as CFDictionary) }

        let id = "test-id"
        let serialized = Data([0x00, 0xFF])
        let cached = useCache ? Data([0xFE]) : nil
        let expected = cached ?? serialized
        let model = Credential(id: id, payload: serialized, dataCache: cached)
        let key = Credential.compositeKey(id)

        #expect(try await service.fetch(Credential.self, id: id) == nil)
        try await service.save(account: id, data: Data([0xAA]))
        try await service.save(model)

        #expect(try await service.fetchData(account: key) == expected)
        let fetched = try #require(try await service.fetch(Credential.self, id: id))
        #expect(fetched.id == id)
        #expect(fetched.payload == expected)

        try await service.delete(Credential.self, id: id)
        try await service.delete(Credential.self, id: id)
        #expect(try await service.fetch(Credential.self, id: id) == nil)
        #expect(try await service.fetchData(account: id) == Data([0xAA]))
    }

    private struct Credential: Storable {
        let id: String
        let payload: Data
        let dataCache: Data?

        init(id: String, payload: Data, dataCache: Data?) {
            self.id = id
            self.payload = payload
            self.dataCache = dataCache
        }

        init?(id: String, data: Data) {
            self.init(id: id, payload: data, dataCache: nil)
        }

        func serialize() throws -> Data {
            payload
        }

        static func compositeKey(_ id: String) -> String {
            "credential/\(id)"
        }
    }
}

#endif
