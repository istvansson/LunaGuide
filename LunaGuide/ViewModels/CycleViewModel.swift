import Foundation
import Combine
import CoreData

class CycleViewModel: ObservableObject {

    @Published var currentDay: Int = 0
    @Published var currentPhase: String = ""
    @Published var daysUntilNextPeriod: Int = 0
    @Published var dailyTip: String = ""
    @Published var hasCycleData: Bool = false
    @Published var cycleLength: Int = 28

    private let context = PersistenceController.shared.container.viewContext

    init() {
        loadLatestCycle()
    }

    func loadLatestCycle() {

        let request: NSFetchRequest<Cycle> = Cycle.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Cycle.startDate, ascending: false)
        ]
        request.fetchLimit = 1

        do {
            if let latestCycle = try context.fetch(request).first {
                hasCycleData = true
                updateCycleData(cycle: latestCycle)
            } else {
                hasCycleData = false
                currentPhase = "Unknown"
                currentDay = 0
                dailyTip = Loc.t("Log your first cycle to start tracking.")
            }
        } catch {
            print("Fetch error:", error)
        }
    }

    func updateCycleData(cycle: Cycle) {

        guard let startDate = cycle.startDate else { return }

        let length = Int(cycle.length)
        let periodLength = fetchPeriodLength()
        let day = CycleCalculator.calculateCycleDay(lastPeriodStart: startDate)
        let clampedDay = max(1, min(day, length + 30))

        let phase = CycleCalculator.calculatePhase(
            cycleDay: clampedDay,
            cycleLength: length,
            periodLength: periodLength
        )

        let daysLeft = CycleCalculator.daysUntilNextPeriod(
            cycleDay: clampedDay,
            cycleLength: length
        )

        currentDay = clampedDay
        currentPhase = phase
        daysUntilNextPeriod = daysLeft
        cycleLength = length

        generateDailyTip()

        let watchContext = WatchCycleContext(
            phase: phase,
            cycleDay: clampedDay,
            daysUntilPeriod: daysLeft,
            dailyTip: dailyTip
        )
        WatchConnectivityManager.shared.pushCycleContext(watchContext)
    }

    func save() {
        do {
            try context.save()
        } catch {
            print("Save error:", error)
        }
    }

    func generateDailyTip() {
        switch currentPhase {
        case "Menstrual":  dailyTip = Loc.t("Rest and focus on iron-rich foods.")
        case "Follicular": dailyTip = Loc.t("Great time to start new projects.")
        case "Ovulation":  dailyTip = Loc.t("Energy is high. Try intense workouts.")
        case "Luteal":     dailyTip = Loc.t("Reduce caffeine and prioritize sleep.")
        default:           dailyTip = Loc.t("Log your cycle to get personalised tips.")
        }
    }

    // MARK: - Private

    private func fetchPeriodLength() -> Int {
        let req: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
        req.fetchLimit = 1
        let profile = try? context.fetch(req).first
        return Int(profile?.periodLength ?? 5)
    }
}
