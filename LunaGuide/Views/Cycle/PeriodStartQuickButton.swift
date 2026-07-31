import SwiftUI

/// One-tap button shown on the dashboard when period is due or overdue.
/// Lets the user log today's start instantly without navigating away.
struct PeriodStartQuickButton: View {

    var daysUntilPeriod: Int
    var onTap: () -> Void

    var body: some View {

        // Show when within 2 days of predicted period or already overdue
        guard daysUntilPeriod <= 2 else { return AnyView(EmptyView()) }

        return AnyView(
            Button {
                Haptics.medium()
                onTap()
            } label: {
                HStack(spacing: 12) {

                    Image(systemName: "drop.fill")
                        .foregroundColor(.red)
                        .font(.title3)

                    VStack(alignment: .leading, spacing: 2) {

                        if daysUntilPeriod < 0 {
                            Text("Period overdue by \(abs(daysUntilPeriod)) day\(abs(daysUntilPeriod) == 1 ? "" : "s")")
                                .font(.subheadline)
                                .bold()
                        } else if daysUntilPeriod == 0 {
                            Text("Period expected today")
                                .font(.subheadline)
                                .bold()
                        } else {
                            Text("Period expected in \(daysUntilPeriod) day\(daysUntilPeriod == 1 ? "" : "s")")
                                .font(.subheadline)
                                .bold()
                        }

                        Text("Tap to log period start")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.red)
                        .font(.title2)
                }
                .padding(14)
                .background(Color.red.opacity(0.08))
                .cornerRadius(14)
            }
            .buttonStyle(.plain)
        )
    }
}
