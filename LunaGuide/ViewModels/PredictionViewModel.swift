import Foundation
import Combine
import CoreData

@MainActor
class PredictionViewModel: ObservableObject {

    @Published var prediction: CyclePrediction?

    private let context = PersistenceController.shared.container.viewContext

    func loadPrediction() {

        // Pro feature gate
        if !SubscriptionManager.shared.isPro {
            prediction = nil
            return
        }

        let request: NSFetchRequest<Cycle> = Cycle.fetchRequest()

        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Cycle.startDate, ascending: false)
        ]

        do {
            let cycles = try context.fetch(request)

            prediction = CyclePredictionEngine.predict(cycles: cycles)

        } catch {
            print("Prediction error:", error)
        }
    }
}
