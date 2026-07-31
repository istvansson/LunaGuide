import SwiftUI

struct UpgradeTeaserCard: View {

    var body: some View {

        NavigationLink(destination: PaywallView()) {

            HStack(spacing: 14) {

                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundColor(LunaTheme.accent)
                    .frame(width: 44, height: 44)
                    .background(LunaTheme.accent.opacity(0.1))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text("Unlock deeper insights 💎")
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.primary)
                    Text("See smart explanations, predictions & trends")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .padding()
            .background(LunaTheme.warmBeige)
            .cornerRadius(14)
        }
    }
}
