import Foundation

class MemoryStorage {

    static let key = "user_memory"

    static func save(memory: AdvancedUserMemory) {
        guard let data = try? JSONEncoder().encode(memory) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func load() -> AdvancedUserMemory {
        guard
            let data = UserDefaults.standard.data(forKey: key),
            let memory = try? JSONDecoder().decode(AdvancedUserMemory.self, from: data)
        else {
            return AdvancedUserMemory()
        }
        return memory
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
