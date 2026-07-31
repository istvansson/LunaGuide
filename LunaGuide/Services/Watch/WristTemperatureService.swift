import Foundation
import HealthKit

/// Reads the wrist temperature samples that Apple Watch (Series 8+ and Ultra)
/// records during sleep. These are the most reliable ovulation predictor
/// available without an actual basal thermometer.
class WristTemperatureService {

    static let shared = WristTemperatureService()

    private let healthStore = HKHealthStore()

    // MARK: Authorization

    func requestAuthorization() async {

        guard HKHealthStore.isHealthDataAvailable() else { return }

        guard let tempType = HKObjectType.quantityType(
            forIdentifier: .appleSleepingWristTemperature
        ) else { return }

        do {
            try await healthStore.requestAuthorization(
                toShare: [],
                read: [tempType]
            )
        } catch {
            print("Wrist temp authorization error:", error)
        }
    }

    // MARK: Fetch baseline temperature

    /// Fetches the user's baseline wrist temperature from the last 30 days.
    /// Returns nil if the user has no Watch with this sensor.
    func fetchBaseline() async -> Double? {

        guard let type = HKObjectType.quantityType(
            forIdentifier: .appleSleepingWristTemperature
        ) else { return nil }

        let end = Date()
        guard let start = Calendar.current.date(
            byAdding: .day, value: -30, to: end
        ) else { return nil }

        let predicate = HKQuery.predicateForSamples(
            withStart: start, end: end
        )

        return await withCheckedContinuation { continuation in

            let query = HKStatisticsQuery(
                quantityType: type,
                quantitySamplePredicate: predicate,
                options: .discreteAverage
            ) { _, statistics, _ in

                let avg = statistics?.averageQuantity()?.doubleValue(
                    for: .degreeCelsius()
                )
                continuation.resume(returning: avg)
            }

            healthStore.execute(query)
        }
    }

    // MARK: Detect ovulation shift

    /// Returns true if the recent (3-day) average is meaningfully higher
    /// than the 30-day baseline — a sign of post-ovulation luteal phase shift.
    func detectOvulationShift() async -> Bool {

        guard let baseline = await fetchBaseline() else { return false }

        guard let type = HKObjectType.quantityType(
            forIdentifier: .appleSleepingWristTemperature
        ) else { return false }

        let end = Date()
        guard let start = Calendar.current.date(
            byAdding: .day, value: -3, to: end
        ) else { return false }

        let predicate = HKQuery.predicateForSamples(
            withStart: start, end: end
        )

        return await withCheckedContinuation { continuation in

            let query = HKStatisticsQuery(
                quantityType: type,
                quantitySamplePredicate: predicate,
                options: .discreteAverage
            ) { _, statistics, _ in

                guard let recent = statistics?.averageQuantity()?
                    .doubleValue(for: .degreeCelsius()) else {
                    continuation.resume(returning: false)
                    return
                }

                // 0.2°C above baseline = significant shift
                let shifted = (recent - baseline) >= 0.2
                continuation.resume(returning: shifted)
            }

            healthStore.execute(query)
        }
    }
}
