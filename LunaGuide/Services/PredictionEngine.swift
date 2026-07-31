import Foundation

class PredictionEngine {

    /// True if 3 of the last 5 energy values are <= 2.
    static func predictLowEnergy(memory: AdvancedUserMemory) -> Bool {
        let recent = Array(memory.energyHistory.suffix(5))
        let lowCount = recent.filter { $0 <= 2 }.count
        return lowCount >= 3
    }

    /// True if 3 of the last 5 mood values are <= 2.
    static func predictMoodDip(memory: AdvancedUserMemory) -> Bool {
        let recent = Array(memory.moodHistory.suffix(5))
        let lowCount = recent.filter { $0 <= 2 }.count
        return lowCount >= 3
    }

    /// Average sleep over the last `count` records.
    static func averageSleep(memory: AdvancedUserMemory, count: Int = 7) -> Double {
        let recent = Array(memory.sleepHistory.suffix(count))
        return MemoryEngine.average(recent)
    }

    /// Build a human-readable trends summary for display in insight cards.
    static func patternSummary(memory: AdvancedUserMemory) -> String {

        var lines: [String] = []

        if predictLowEnergy(memory: memory) {
            lines.append("- recurring low energy in recent days")
        }
        if predictMoodDip(memory: memory) {
            lines.append("- recurring mood drops in recent days")
        }

        let avgSleep = averageSleep(memory: memory)
        if avgSleep > 0 {
            lines.append(String(format: "- average sleep: %.1fh", avgSleep))
        }

        if let common = MemoryEngine.mostCommonSymptom(in: memory) {
            lines.append("- most common symptom logged: \(common)")
        }

        if lines.isEmpty {
            return "No long-term patterns detected yet."
        }

        return "User long-term patterns:\n" + lines.joined(separator: "\n")
    }
}
