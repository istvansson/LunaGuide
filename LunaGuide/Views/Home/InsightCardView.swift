import SwiftUI

struct InsightCardView: View {

    var prediction: CyclePrediction

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            Label("Smart Insight 🧠", systemImage: "sparkles")
                .font(.headline)
                .foregroundColor(LunaTheme.accent)

            Text("Next period:")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(prediction.nextPeriodDate, style: .date)
                .font(.title3)
                .bold()

            Text("Ovulation:")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(prediction.ovulationDate, style: .date)

            HStack {
                Text("Confidence:")
                Text("\(Int(prediction.confidence * 100))%")
                    .foregroundColor(LunaTheme.accent)
                    .bold()
            }
            .font(.caption)
            .foregroundColor(.gray)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.accent.opacity(0.08))
        .cornerRadius(12)
    }
}
