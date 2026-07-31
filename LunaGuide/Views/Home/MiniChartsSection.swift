import SwiftUI

struct MiniChartsSection: View {

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            Label("Your Trends", systemImage: "chart.line.uptrend.xyaxis")
                .font(.headline)
                .foregroundColor(LunaTheme.textPrimary)

            HStack(spacing: 12) {
                MiniChartPlaceholder(title: "Mood",   icon: "face.smiling",   color: LunaTheme.blush)
                MiniChartPlaceholder(title: "Energy", icon: "bolt.fill",      color: LunaTheme.amber)
            }
        }
    }
}

struct MiniChartPlaceholder: View {

    let title: String
    let icon: String
    var color: Color = LunaTheme.accent

    var body: some View {

        VStack(spacing: 8) {

            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
            }

            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.15))
                .frame(height: 56)
                .overlay(
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundColor(color.opacity(0.5))
                )
        }
        .padding(12)
        .background(LunaTheme.card)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .frame(maxWidth: .infinity)
    }
}
