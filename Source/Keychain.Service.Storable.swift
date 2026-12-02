import SwanCore

public extension Keychain.Service {
    /// Saves the model's data under its composite key, using its cache when provided.
    func save(_ object: some Storable) async throws {
        try await save(account: object.compositeKey, data: object.data)
    }

    /// Reads the model's data by composite key and reconstructs it with the original identifier.
    ///
    /// Returns `nil` if the item is missing or the model's initializer returns `nil`.
    func fetch<Value: Storable>(_ type: Value.Type, id: String) async throws -> Value? {
        guard let data = try await fetchData(account: type.compositeKey(id)) else { return nil }
        return try type.init(id: id, data: data)
    }

    /// Deletes the model's entry by composite key. An absent entry is treated as already deleted.
    func delete<Value: Storable>(_ type: Value.Type, id: String) async throws {
        try await delete(account: type.compositeKey(id))
    }
}
