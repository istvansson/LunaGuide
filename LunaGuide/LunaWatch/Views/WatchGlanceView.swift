import SwiftUI

struct WatchGlanceView: View {

    @EnvironmentObject var store: WatchStore

    var body: some View {

        VStack(spacing: 8) {

            Text(store.context.phaseEmoji)
                .font(.system(size: 36))

            Text("Day \(store.context.cycleDay)")
                .font(.title3)
                .bold()

            Text(store.context.phase)
                .font(.caption)
                .foregroundColor(Color(red: 0.36, green: 0.48, blue: 0.31)) // sage green

            Divider()
                .padding(.horizontal, 12)

            VStack(spacing: 2) {

                if store.context.daysUntilPeriod == 0 {
                    Text("Period today")
                        .font(.caption2)
                        .foregroundColor(.red)
                } else if store.context.daysUntilPeriod < 0 {
                    Text("\(abs(store.context.daysUntilPeriod))d overdue")
                        .font(.caption2)
                        .foregroundColor(.red)
                } else {
                    Text("\(store.context.daysUntilPeriod) days")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text("until period")
                        .font(.system(size: 9))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
