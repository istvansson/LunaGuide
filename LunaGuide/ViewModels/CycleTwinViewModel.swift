import Foundation
import Combine
import CoreData

class CycleTwinViewModel: ObservableObject {

    @Published var match: CycleTwinProfile?
    @Published var communityCount: Int = 0
    @Published var cycleLength: Int = 28        // real value from CoreData

    private let context = PersistenceController.shared.container.viewContext

    func loadMatch(currentPhase: String) {

        // 1. Get real cycle length from CoreData
        let request: NSFetchRequest<Cycle> = Cycle.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Cycle.startDate, ascending: false)
        ]
        request.fetchLimit = 1

        let realLength: Int
        if let latest = try? context.fetch(request).first {
            realLength = Int(latest.length)
        } else {
            realLength = 28
        }

        cycleLength = realLength

        // 2. Get dominant symptom from memory
        let memory = MemoryStorage.load()
        let dominant = MemoryEngine.mostCommonSymptom(in: memory) ?? "energy"

        // 3. Find match using real data
        match = CycleTwinMatcher.findMatch(
            cycleLength: realLength,
            currentPhase: currentPhase,
            dominantSymptom: dominant
        )

        communityCount = CycleTwinMatcher.communityCount(for: currentPhase)
    }
}
