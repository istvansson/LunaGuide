import Foundation
import CoreData

class ChartDataService {

    static func buildData(symptoms: [Symptom]) -> [SymptomDataPoint] {

        symptoms.map {
            SymptomDataPoint(
                date: $0.date ?? Date(),
                mood: Int($0.mood),
                energy: Int($0.energy),
                cramps: Int($0.cramps)
            )
        }
    }
}
