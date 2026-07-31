import Foundation
import HealthKit

class HealthKitManager {

    static let shared = HealthKitManager()

    let healthStore = HKHealthStore()

    // MARK: Request permission

    func requestAuthorization() {

        guard HKHealthStore.isHealthDataAvailable() else { return }

        guard
            let heartRate = HKObjectType.quantityType(forIdentifier: .heartRate),
            let sleep    = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)
        else { return }

        let readTypes: Set<HKObjectType> = [heartRate, sleep]

        healthStore.requestAuthorization(toShare: [], read: readTypes) { success, error in
            if let error { print("HealthKit auth error:", error) }
            print("HealthKit authorized:", success)
        }
    }
}

// MARK: - Heart Rate

extension HealthKitManager {

    func fetchHeartRate(completion: @escaping ([Double]) -> Void) {

        guard let type = HKQuantityType.quantityType(forIdentifier: .heartRate) else {
            completion([]); return
        }

        guard let start = Calendar.current.date(byAdding: .day, value: -7, to: Date()) else {
            completion([]); return
        }

        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date())

        let query = HKSampleQuery(
            sampleType: type,
            predicate: predicate,
            limit: 50,
            sortDescriptors: nil
        ) { _, samples, _ in

            let results = (samples as? [HKQuantitySample])?.map {
                $0.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
            } ?? []

            completion(results)
        }

        healthStore.execute(query)
    }
}

// MARK: - Sleep

extension HealthKitManager {

    func fetchSleep(completion: @escaping ([Double]) -> Void) {

        guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
            completion([]); return
        }

        guard let start = Calendar.current.date(byAdding: .day, value: -7, to: Date()) else {
            completion([]); return
        }

        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date())

        let query = HKSampleQuery(
            sampleType: type,
            predicate: predicate,
            limit: 50,
            sortDescriptors: nil
        ) { _, samples, _ in

            let results = (samples as? [HKCategorySample])?.map {
                $0.endDate.timeIntervalSince($0.startDate) / 3600
            } ?? []

            completion(results)
        }

        healthStore.execute(query)
    }
}
