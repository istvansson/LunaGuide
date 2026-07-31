import Foundation
import CoreData

/// Saves quick logs received from the Apple Watch into CoreData
/// and feeds the memory engine.
class QuickLogIngester {

    static func save(payload: QuickLogPayload) {

        let context = PersistenceController.shared.container.viewContext

        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!

        let request: NSFetchRequest<Symptom> = Symptom.fetchRequest()
        request.predicate = NSPredicate(
            format: "date >= %@ AND date < %@",
            today as NSDate,
            tomorrow as NSDate
        )

        do {
            let results = try context.fetch(request)

            let symptom: Symptom

            if let existing = results.first {
                symptom = existing
            } else {
                symptom = Symptom(context: context)
                symptom.id = UUID()
                symptom.date = Date()
            }

            symptom.mood = Int16(payload.mood)
            symptom.energy = Int16(payload.energy)

            try context.save()

            // Feed memory engine
            MemoryEngine.update(
                mood: payload.mood,
                energy: payload.energy,
                symptom: ""
            )

            print("Watch quick log saved: mood \(payload.mood), energy \(payload.energy)")

        } catch {
            print("Watch quick log save error:", error)
        }
    }
}
