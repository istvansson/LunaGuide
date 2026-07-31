import Foundation
import Combine
import CoreData

class SymptomLoggerViewModel: ObservableObject {

    @Published var mood: Int = 3
    @Published var energy: Double = 3
    @Published var cramps: Double = 0
    @Published var bloating: Double = 0
    @Published var skin: Double = 0
    @Published var notes: String = ""

    private let context = PersistenceController.shared.container.viewContext

    init() {
        loadTodaySymptom()
    }

    // MARK: - Load Today

    func loadTodaySymptom() {

        let request: NSFetchRequest<Symptom> = Symptom.fetchRequest()
        let (today, tomorrow) = todayBounds()

        request.predicate = NSPredicate(
            format: "date >= %@ AND date < %@",
            today as NSDate,
            tomorrow as NSDate
        )

        do {
            if let todaySymptom = try context.fetch(request).first {
                mood = Int(todaySymptom.mood)
                energy = Double(todaySymptom.energy)
                cramps = Double(todaySymptom.cramps)
                bloating = Double(todaySymptom.bloating)
                skin = Double(todaySymptom.skin)
                notes = todaySymptom.notes ?? ""
            }
        } catch {
            print("Load error:", error)
        }
    }

    // MARK: - Save

    func saveSymptom() {

        let (today, tomorrow) = todayBounds()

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

            symptom.mood = Int16(mood)
            symptom.energy = Int16(energy)
            symptom.cramps = Int16(cramps)
            symptom.bloating = Int16(bloating)
            symptom.skin = Int16(skin)
            symptom.notes = notes

            try context.save()

            MemoryEngine.update(
                mood: mood,
                energy: Int(energy),
                symptom: pickDominantSymptom()
            )

        } catch {
            print("Save error:", error)
        }
    }

    /// Picks the strongest symptom of the day for memory tracking.
    private func pickDominantSymptom() -> String {
        let signals: [(String, Double)] = [
            ("cramps", cramps),
            ("bloating", bloating),
            ("skin", skin)
        ]
        if let strongest = signals.max(by: { $0.1 < $1.1 }), strongest.1 >= 1 {
            return strongest.0
        }
        return ""
    }

    /// Returns (startOfDay, startOfNextDay) without force-unwrapping.
    private func todayBounds() -> (Date, Date) {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = today.addingTimeInterval(86_400)
        return (today, tomorrow)
    }
}
