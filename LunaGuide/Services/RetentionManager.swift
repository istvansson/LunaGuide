import Foundation

class RetentionManager {

    static func markActiveUser() {

        UserDefaults.standard.set(Date(), forKey: "last_active")
    }

    static func daysSinceLastActive() -> Int {

        let last = UserDefaults.standard.object(forKey: "last_active") as? Date

        guard let last else { return 999 }

        return Calendar.current.dateComponents(
            [.day],
            from: last,
            to: Date()
        ).day ?? 999
    }
}
