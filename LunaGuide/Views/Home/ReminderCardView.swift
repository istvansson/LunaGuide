import SwiftUI

struct ReminderCardView: View {

    var body: some View {

        HStack(spacing: 14) {

            Image(systemName: "bell.fill")
                .font(.title2)
                .foregroundColor(LunaTheme.amber)
                .frame(width: 44, height: 44)
                .background(LunaTheme.amber.opacity(0.15))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text("Reminders 🔔")
                    .font(.subheadline)
                    .bold()
                Text("Hydration · Vitamins · Cycle tracking")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.amber.opacity(0.08))
        .cornerRadius(14)
    }
}
