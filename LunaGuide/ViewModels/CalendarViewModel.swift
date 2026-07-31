import Foundation
import Combine
import CoreData

class CalendarViewModel: ObservableObject {

    @Published var days: [Date] = []
    @Published var periodDays: [Date] = []
    @Published var fertileDays: [Date] = []
    @Published var leadingEmptyCells: Int = 0
    @Published var monthTitle: String = ""

    private var displayedMonth: Date = Date()
    private let context = PersistenceController.shared.container.viewContext

    init() {
        generateMonth(for: displayedMonth)
        loadCycleData()
    }

    // MARK: - Month navigation

    func goToPreviousMonth() {
        displayedMonth = Calendar.current.date(
            byAdding: .month, value: -1, to: displayedMonth
        ) ?? displayedMonth
        generateMonth(for: displayedMonth)
        loadCycleData()
    }

    func goToNextMonth() {
        displayedMonth = Calendar.current.date(
            byAdding: .month, value: 1, to: displayedMonth
        ) ?? displayedMonth
        generateMonth(for: displayedMonth)
        loadCycleData()
    }

    // MARK: - Generate month

    func generateMonth(for date: Date) {

        let calendar = Calendar.current

        guard let monthInterval = calendar.dateInterval(of: .month, for: date) else { return }

        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        monthTitle = formatter.string(from: date)

        var dates: [Date] = []
        var current = monthInterval.start

        while current < monthInterval.end {
            dates.append(current)
            guard let next = calendar.date(byAdding: .day, value: 1, to: current) else { break }
            current = next
        }

        days = dates

        // Monday-first offset (ISO week)
        let firstWeekday = calendar.component(.weekday, from: monthInterval.start)
        leadingEmptyCells = (firstWeekday + 5) % 7
    }

    // MARK: - Load Cycle

    func loadCycleData() {

        let cycleReq: NSFetchRequest<Cycle> = Cycle.fetchRequest()
        cycleReq.sortDescriptors = [NSSortDescriptor(keyPath: \Cycle.startDate, ascending: false)]
        cycleReq.fetchLimit = 1

        let profileReq: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
        profileReq.fetchLimit = 1

        do {
            let profile = try context.fetch(profileReq).first
            let periodLength = Int(profile?.periodLength ?? 5)

            if let cycle = try context.fetch(cycleReq).first,
               let startDate = cycle.startDate {
                generatePeriodDays(startDate: startDate, periodLength: periodLength)
                generateFertileDays(startDate: startDate, cycleLength: Int(cycle.length))
            }
        } catch {
            print("CalendarViewModel fetch error:", error)
        }
    }

    // MARK: - Period Days

    func generatePeriodDays(startDate: Date, periodLength: Int) {

        let calendar = Calendar.current
        periodDays = (0..<periodLength).compactMap {
            calendar.date(byAdding: .day, value: $0, to: startDate)
        }
    }

    // MARK: - Fertile Window

    func generateFertileDays(startDate: Date, cycleLength: Int) {

        let calendar = Calendar.current
        let ovulationDay = cycleLength - 14

        fertileDays = (-2...2).compactMap {
            calendar.date(byAdding: .day, value: ovulationDay + $0, to: startDate)
        }
    }
}
