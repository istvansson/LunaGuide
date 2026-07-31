import WidgetKit
import SwiftUI

// ─── Provider ─────────────────────────────────────────────────────────────────

struct LunaComplicationProvider: TimelineProvider {

    func placeholder(in context: Context) -> LunaComplicationEntry {
        LunaComplicationEntry(
            date: Date(),
            phase: "Luteal",
            cycleDay: 18,
            daysUntilPeriod: 4
        )
    }

    func getSnapshot(in context: Context,
                     completion: @escaping (LunaComplicationEntry) -> Void) {

        completion(loadEntry())
    }

    func getTimeline(in context: Context,
                     completion: @escaping (Timeline<LunaComplicationEntry>) -> Void) {

        let entry = loadEntry()

        // Refresh next morning
        let next = Calendar.current.date(
            byAdding: .hour, value: 6, to: Date()
        ) ?? Date()

        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadEntry() -> LunaComplicationEntry {

        // Read shared cached context
        if let data = UserDefaults.standard.data(forKey: "luna_watch_context"),
           let context = try? JSONDecoder().decode(WatchContext.self, from: data) {
            return LunaComplicationEntry(
                date: Date(),
                phase: context.phase,
                cycleDay: context.cycleDay,
                daysUntilPeriod: context.daysUntilPeriod
            )
        }

        return LunaComplicationEntry(
            date: Date(),
            phase: "Unknown",
            cycleDay: 0,
            daysUntilPeriod: 0
        )
    }
}

// ─── Entry ────────────────────────────────────────────────────────────────────

struct LunaComplicationEntry: TimelineEntry {
    let date: Date
    let phase: String
    let cycleDay: Int
    let daysUntilPeriod: Int

    var phaseEmoji: String {
        switch phase {
        case "Menstrual":  return "🌑"
        case "Follicular": return "🌒"
        case "Ovulation":  return "🌕"
        case "Luteal":     return "🌘"
        default:           return "🌙"
        }
    }
}

// ─── Complication views ───────────────────────────────────────────────────────

struct LunaComplicationView: View {

    @Environment(\.widgetFamily) var family
    var entry: LunaComplicationEntry

    var body: some View {
        switch family {
        case .accessoryCircular: circularView
        case .accessoryCorner:   cornerView
        case .accessoryInline:   inlineView
        case .accessoryRectangular: rectangularView
        default: circularView
        }
    }

    private var circularView: some View {
        ZStack {
            AccessoryWidgetBackground()

            VStack(spacing: 0) {
                Text(entry.phaseEmoji)
                    .font(.system(size: 14))
                Text("D\(entry.cycleDay)")
                    .font(.system(size: 12, weight: .bold))
            }
        }
    }

    private var cornerView: some View {
        Text("\(entry.phaseEmoji) D\(entry.cycleDay)")
            .font(.caption)
    }

    private var inlineView: some View {
        Text("\(entry.phaseEmoji) Day \(entry.cycleDay) · \(entry.daysUntilPeriod)d")
            .font(.caption2)
    }

    private var rectangularView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(entry.phaseEmoji)
                Text("Day \(entry.cycleDay)")
                    .font(.caption.bold())
            }
            Text(entry.phase)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
            Text("\(entry.daysUntilPeriod)d to period")
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
    }
}

// ─── Widget definition ────────────────────────────────────────────────────────

struct LunaComplication: Widget {

    let kind: String = "LunaComplication"

    var body: some WidgetConfiguration {

        StaticConfiguration(kind: kind, provider: LunaComplicationProvider()) { entry in
            LunaComplicationView(entry: entry)
        }
        .configurationDisplayName("Luna Cycle")
        .description("See your cycle day and phase at a glance.")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryCorner,
            .accessoryInline,
            .accessoryRectangular
        ])
    }
}
