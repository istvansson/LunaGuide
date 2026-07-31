import Foundation

struct AdvancedUserMemory: Codable {

    var moodHistory: [Int] = []

    var energyHistory: [Int] = []

    var symptomHistory: [String] = []

    var sleepHistory: [Double] = []

    var cyclePhases: [String] = []

    /// Truncate history arrays to keep storage bounded.
    /// Call after every update.
    mutating func trim(maxCount: Int = 365) {
        if moodHistory.count > maxCount {
            moodHistory.removeFirst(moodHistory.count - maxCount)
        }
        if energyHistory.count > maxCount {
            energyHistory.removeFirst(energyHistory.count - maxCount)
        }
        if symptomHistory.count > maxCount {
            symptomHistory.removeFirst(symptomHistory.count - maxCount)
        }
        if sleepHistory.count > maxCount {
            sleepHistory.removeFirst(sleepHistory.count - maxCount)
        }
        if cyclePhases.count > maxCount {
            cyclePhases.removeFirst(cyclePhases.count - maxCount)
        }
    }
}
