import Foundation
import CoreData

class UserPatternEngine {

    static func analyze(symptoms: [Symptom]) -> UserPattern {

        let moods = symptoms.map { Int($0.mood) }
        let energy = symptoms.map { Int($0.energy) }
        let cramps = symptoms.map { Int($0.cramps) }

        return UserPattern(
            avgMood: average(moods),
            avgEnergy: average(energy),
            avgCramps: average(cramps),
            lowEnergyDays: energy.filter { $0 <= 2 }.count
        )
    }

    static func average(_ values: [Int]) -> Double {
        guard !values.isEmpty else { return 0 }
        return Double(values.reduce(0, +)) / Double(values.count)
    }
}
