import Foundation
import Combine
import CoreData

class InsightViewModel: ObservableObject {

    @Published var insight: InsightExplanation?

    func calculateInsight(symptom: Symptom) {

        let memory = MemoryStorage.load()

        insight = InsightEngine.generate(
            mood: Int(symptom.mood),
            energy: Int(symptom.energy),
            cramps: Int(symptom.cramps),
            phase: symptom.phase ?? "",
            memory: memory
        )
    }
}
