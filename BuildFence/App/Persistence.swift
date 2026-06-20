import Foundation

// MARK: - Tiny JSON-in-UserDefaults persistence layer (no SPM, fully local)

enum Persistence {
    private static let defaults = UserDefaults.standard

    static func save<T: Encodable>(_ value: T, key: String) {
        do {
            let data = try JSONEncoder().encode(value)
            defaults.set(data, forKey: key)
        } catch {
            // Encoding a local model should not fail; ignore silently to avoid crashing the UI.
        }
    }

    static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    static func rawData(key: String) -> Data? { defaults.data(forKey: key) }

    static func remove(key: String) { defaults.removeObject(forKey: key) }
}

enum StoreKeys {
    static let runs = "bf.runs.v1"
    static let reminders = "bf.reminders.v1"
    static let appState = "bf.appstate.v1"
}
