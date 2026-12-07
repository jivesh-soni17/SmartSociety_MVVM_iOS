import Foundation

final class LocalStorage {
    static let shared = LocalStorage()
    private let defaults = UserDefaults.standard
    
    private init() {}
    
    func set<T: Codable>(_ value: T?, forKey key: String) {
        guard let value = value else {
            defaults.removeObject(forKey: key)
            return
        }
        if let encoded = try? JSONEncoder().encode(value) {
            defaults.set(encoded, forKey: key)
        }
    }
    
    func get<T: Codable>(forKey key: String, as type: T.Type) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
    
    func setPrimitive(_ value: Any?, forKey key: String) {
        if let value = value {
            defaults.set(value, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }
    
    func getPrimitive(forKey key: String) -> Any? {
        return defaults.object(forKey: key)
    }
    
    func getString(forKey key: String) -> String? {
        return defaults.string(forKey: key)
    }
    
    func getBool(forKey key: String) -> Bool {
        return defaults.bool(forKey: key)
    }
    
    func remove(forKey key: String) {
        defaults.removeObject(forKey: key)
    }
    
    func clearAll() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()
    }
}
