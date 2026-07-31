import SwiftUI
import Charts

struct CrampsChartView: View {

    var data: [SymptomDataPoint]

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Label("cramps_chart_title", systemImage: "waveform.path.ecg")
                .font(.headline)
                .foregroundColor(LunaTheme.blush)

            Chart(data) {
                LineMark(
                    x: .value("Date", $0.date),
                    y: .value("Cramps", $0.cramps)
                )
                .foregroundStyle(LunaTheme.blush)

                AreaMark(
                    x: .value("Date", $0.date),
                    y: .value("Cramps", $0.cramps)
                )
                .foregroundStyle(LunaTheme.blush.opacity(0.1))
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
