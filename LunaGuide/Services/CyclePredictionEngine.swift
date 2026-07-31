import Foundation
import CoreData

class CyclePredictionEngine {

    // MARK: Public API

    static func predict(cycles: [Cycle]) -> CyclePrediction {

        guard cycles.count >= 2,
              let lastCycle = cycles.first,
              let lastStart = lastCycle.startDate else {

            return CyclePrediction(
                averageLength: 28,
                nextPeriodDate: Date(),
                ovulationDate: Date(),
                confidence: 0.3
            )
        }

        let lengths = cycles.map { Int($0.length) }

        let average = calculateAverage(lengths)

        let nextPeriod = Calendar.current.date(
            byAdding: .day,
            value: average,
            to: lastStart
        ) ?? Date()

        let ovulation = Calendar.current.date(
            byAdding: .day,
            value: average - 14,
            to: lastStart
        ) ?? Date()

        let confidence = calculateConfidence(lengths: lengths)

        return CyclePrediction(
            averageLength: average,
            nextPeriodDate: nextPeriod,
            ovulationDate: ovulation,
            confidence: confidence
        )
    }

    // MARK: Average

    static func calculateAverage(_ values: [Int]) -> Int {
        guard !values.isEmpty else { return 28 }

        let sum = values.reduce(0, +)
        return sum / values.count
    }

    // MARK: Confidence Score

    static func calculateConfidence(lengths: [Int]) -> Double {
        guard lengths.count > 1 else { return 0.3 }

        let avg = Double(calculateAverage(lengths))

        let variance = lengths.map {
            pow(Double($0) - avg, 2)
        }
        .reduce(0, +) / Double(lengths.count)

        let stability = max(0, 1 - (variance / 50))

        return min(1.0, stability)
    }
}
