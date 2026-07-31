import SwiftUI
import CoreData

struct CycleHistoryView: View {

    @Environment(\.managedObjectContext) private var context

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Cycle.startDate, ascending: false)]
    )
    var cycles: FetchedResults<Cycle>

    @FetchRequest(sortDescriptors: [])
    private var users: FetchedResults<UserProfile>

    private var periodLength: Int { Int(users.first?.periodLength ?? 5) }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()

    var body: some View {

        List {

            if !cycles.isEmpty {
                Section {
                    statsHeader
                }
            }

            Section("History") {
                ForEach(cycles) { cycle in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(formatDate(cycle.startDate))
                            .font(.headline)
                        Label("\(cycle.length) day cycle", systemImage: "arrow.triangle.2.circlepath")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 2)
                }
                .onDelete(perform: deleteCycles)
            }
        }
        .navigationTitle("Cycle History")
    }

    // MARK: Stats header

    private var statsHeader: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                statTile(
                    icon: "number",
                    label: "Cycles tracked",
                    value: "\(cycles.count)"
                )
                statTile(
                    icon: "arrow.triangle.2.circlepath",
                    label: "Avg. cycle",
                    value: "\(averageCycleLength) days"
                )
            }
            statTile(
                icon: "drop.fill",
                label: "Avg. period duration",
                value: "\(periodLength) days",
                accent: LunaTheme.blush
            )
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
    }

    private func statTile(
        icon: String,
        label: String,
        value: String,
        accent: Color = LunaTheme.accent
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(accent)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .bold()
            }
            Spacer()
        }
        .padding(12)
        .background(LunaTheme.card)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .frame(maxWidth: .infinity)
    }

    private var averageCycleLength: Int {
        guard !cycles.isEmpty else { return 28 }
        let total = cycles.reduce(0) { $0 + Int($1.length) }
        return total / cycles.count
    }

    // MARK: Delete

    private func deleteCycles(at offsets: IndexSet) {
        offsets.map { cycles[$0] }.forEach(context.delete)
        do {
            try context.save()
            recalculateLengths()
        } catch {
            print("Delete error:", error)
        }
    }

    /// After deletion, recompute each cycle's length as the gap to the next cycle start.
    private func recalculateLengths() {
        let req: NSFetchRequest<Cycle> = Cycle.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(keyPath: \Cycle.startDate, ascending: true)]
        guard let all = try? context.fetch(req), all.count > 1 else { return }
        for i in 0..<all.count - 1 {
            guard let start = all[i].startDate, let next = all[i + 1].startDate else { continue }
            let days = Calendar.current.dateComponents([.day], from: start, to: next).day ?? 28
            all[i].length = Int16(max(15, min(days, 60)))
        }
        try? context.save()
    }

    func formatDate(_ date: Date?) -> String {
        guard let date else { return "—" }
        return Self.dateFormatter.string(from: date)
    }
}
