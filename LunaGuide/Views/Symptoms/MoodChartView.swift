import SwiftUI
import Charts

struct MoodChartView: View {

    var data: [SymptomDataPoint]

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Label("mood_chart_title", systemImage: "face.smiling")
                .font(.headline)
                .foregroundColor(LunaTheme.accent)

            Chart(data) {
                LineMark(
                    x: .value("Date", $0.date),
                    y: .value("Mood", $0.mood)
                )
                .foregroundStyle(LunaTheme.accent)

                AreaMark(
                    x: .value("Date", $0.date),
                    y: .value("Mood", $0.mood)
                )
                .foregroundStyle(LunaTheme.accent.opacity(0.1))
            }
            .frame(height: 180)
            .chartXAxis(.hidden)
        }
        .padding()
        .background(LunaTheme.card)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}
