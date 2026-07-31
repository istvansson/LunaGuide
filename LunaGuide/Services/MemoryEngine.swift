import Foundation

class MemoryEngine {

    /// Update memory with the latest data point and persist it.
    @discardableResult
    static func update(
        mood: Int,
        energy: Int,
        symptom: String,
        sleep: Double? = nil,
        phase: String? = nil
    ) -> AdvancedUserMemory {

        var memory = MemoryStorage.load()

        memory.moodHistory.append(mood)
        memory.energyHistory.append(energy)

        if !symptom.isEmpty {
            memory.symptomHistory.append(symptom)
        }
        if let sleep {
            memory.sleepHistory.append(sleep)
        }
        if let phase {
            memory.cyclePhases.append(phase)
        }

        memory.trim()

        MemoryStorage.save(memory: memory)

        return memory
    }

    /// Most common symptom in the user's history (or nil if empty).
    static func mostCommonSymptom(in memory: AdvancedUserMemory) -> String? {
        let counts = memory.symptomHistory.reduce(into: [String: Int]()) { dict, s in
            dict[s, default: 0] += 1
        }
        return counts.max { $0.value < $1.value }?.key
    }

    /// Average of an Int array, returning Double.
    static func average(_ values: [Int]) -> Double {
        guard !values.isEmpty else { return 0 }
        return Double(values.reduce(0, +)) / Double(values.count)
    }

    static func average(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        return values.reduce(0, +) / Double(values.count)
    }
}
