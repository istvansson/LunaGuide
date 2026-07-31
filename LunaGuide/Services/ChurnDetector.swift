import Foundation

class ChurnDetector {

    static func isAtRisk() -> Bool {

        let days = RetentionManager.daysSinceLastActive()

        return days > 3
    }
}
