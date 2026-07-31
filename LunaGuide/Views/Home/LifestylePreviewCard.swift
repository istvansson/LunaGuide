import SwiftUI

struct LifestylePreviewCard: View {

    var body: some View {

        HStack(spacing: 14) {

            Image(systemName: "leaf.fill")
                .font(.title2)
                .foregroundColor(LunaTheme.accent)
                .frame(width: 44, height: 44)
                .background(LunaTheme.accentLight.opacity(0.2))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text("Today's Nutrition 🍽")
                    .font(.subheadline)
                    .bold()
                Text("Spinach · Oats · Protein")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.accentLight.opacity(0.15))
        .cornerRadius(14)
    }
}
