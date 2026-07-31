import SwiftUI

struct QuickStatsRowView: View {

    var body: some View {

        HStack(spacing: 12) {
            StatCard(title: "Energy",  value: "High",    icon: "bolt.fill",    color: LunaTheme.amber)
            StatCard(title: "Phase",   value: "Luteal",  icon: "moon.circle",  color: LunaTheme.accent)
            StatCard(title: "Mood",    value: "Stable",  icon: "face.smiling", color: LunaTheme.blush)
        }
    }
}

struct StatCard: View {

    let title: String
    let value: String
    let icon: String
    var color: Color = LunaTheme.accent

    var body: some View {

        VStack(spacing: 6) {

            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title3)

            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)

            Text(value)
                .font(.caption)
                .bold()
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(LunaTheme.card)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}
