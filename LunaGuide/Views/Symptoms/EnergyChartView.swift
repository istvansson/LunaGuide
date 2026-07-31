import SwiftUI
import Charts

struct EnergyChartView: View {

    var data: [SymptomDataPoint]

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Label("energy_chart_title", systemImage: "bolt.fill")
                .font(.headline)
                .foregroundColor(LunaTheme.amber)

            Chart(data) {
                LineMark(
                    x: .value("Date", $0.date),
                    y: .value("Energy", $0.energy)
                )
                .foregroundStyle(LunaTheme.amber)

                AreaMark(
                    x: .value("Date", $0.date),
                    y: .value("Energy", $0.energy)
                )
                .foregroundStyle(LunaTheme.amber.opacity(0.12))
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
