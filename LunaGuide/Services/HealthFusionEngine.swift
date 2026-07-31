import Foundation

class HealthFusionEngine {

    static func combine(
        symptoms: [Symptom],
        heartRates: [Double],
        sleep: [Double]
    ) -> HealthInsight {

        let avgSleep =
            sleep.isEmpty
            ? 7
            : sleep.reduce(0, +) / Double(sleep.count)

        let avgHR =
            heartRates.isEmpty
            ? 70
            : heartRates.reduce(0, +) / Double(heartRates.count)

        let moodAvg =
            symptoms.map { Int($0.mood) }.reduce(0, +)
            / max(symptoms.count, 1)

        let energyAdjusted =
            moodAvg
            + (avgSleep > 7 ? 1 : -1)
            + (avgHR > 80 ? -1 : 1)

        return HealthInsight(
            sleepAverage: avgSleep,
            heartRateAverage: avgHR,
            adjustedEnergy: energyAdjusted
        )
    }
}
