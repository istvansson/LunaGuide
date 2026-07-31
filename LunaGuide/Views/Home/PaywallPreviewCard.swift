import SwiftUI

struct PaywallPreviewCard: View {

    var body: some View {

        VStack(spacing: 12) {

            Image(systemName: "lock.fill")
                .font(.title2)
                .foregroundColor(LunaTheme.accent)

            Text("Smart Insights 🔒")
                .font(.headline)

            Text("Upgrade to unlock predictions")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            NavigationLink(destination: PaywallView()) {
                Text("Upgrade to Pro")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(LunaTheme.accent)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(LunaTheme.accent.opacity(0.1))
                    .cornerRadius(20)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(LunaTheme.warmBeige)
        .cornerRadius(16)
    }
}
