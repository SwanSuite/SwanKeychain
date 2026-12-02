import Foundation

public extension Keychain.Service {
    /// Encodes a value as JSON and saves it under the account.
    ///
    /// Supply an encoder to customize the JSON representation. Encoding and Keychain errors are propagated.
    func save<Value: Encodable>(
        account: String,
        value: Value,
        encoder: JSONEncoder = JSONEncoder()
    ) async throws {
        let data = try encoder.encode(value)
        try await save(account: account, data: data)
    }

    /// Decodes the account's stored JSON as the requested type.
    ///
    /// Returns `nil` if the account has no entry. Invalid JSON and type mismatches throw decoding errors.
    func fetchValue<Value: Decodable>(
        _ type: Value.Type,
        account: String,
        decoder: JSONDecoder = JSONDecoder()
    ) async throws -> Value? {
        guard let data = try await fetchData(account: account) else { return nil }
        return try decoder.decode(type, from: data)
    }
}
