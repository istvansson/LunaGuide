import SwiftUI

/// Banner shown next to Watch-only features when no Apple Watch is connected.
/// Uses the "greyed feature + explanation" pattern.
struct WatchOnlyBadge: View {

    var body: some View {

        HStack(spacing: 4) {
            Image(systemName: "applewatch")
                .font(.caption2)
            Text("Watch")
                .font(.caption2)
                .bold()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(Color.secondary.opacity(0.15))
        .foregroundColor(.secondary)
        .clipShape(Capsule())
    }
}

/// Inline row used in settings to show that a feature requires Apple Watch.
struct WatchRequiredRow: View {

    let icon: String
    let title: String
    let description: String

    var body: some View {

        HStack(spacing: 12) {

            Image(systemName: icon)
                .foregroundColor(.secondary)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {

                HStack(spacing: 6) {
                    Text(title)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    WatchOnlyBadge()
                }

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary.opacity(0.7))
            }

            Spacer()
        }
        .opacity(0.65)
    }
}

/// Full-width promotional card shown in Settings when no Watch is paired.
struct WatchPromoCard: View {

    var body: some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack {
                Image(systemName: "applewatch.watchface")
                    .font(.title2)
                    .foregroundColor(LunaTheme.accent)

                Text("Pair an Apple Watch for more")
                    .font(.headline)
            }

            Text("Get cycle-day complications on your watch face, log symptoms with a tap, use wrist temperature for more accurate ovulation detection, and receive mindful breathing reminders during PMS.")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack(spacing: 16) {

                featureBullet(icon: "thermometer", text: "Wrist temperature")
                featureBullet(icon: "moon.zzz.fill", text: "Sleep insights")
                featureBullet(icon: "heart.fill",   text: "HRV tracking")
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [LunaTheme.accent.opacity(0.1), LunaTheme.accentLight.opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(14)
    }

    private func featureBullet(icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(LunaTheme.accent)
            Text(text)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
