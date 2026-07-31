import SwiftUI
import CoreData

struct SymptomChartsView: View {

    @FetchRequest(
        sortDescriptors: [
            NSSortDescriptor(keyPath: \Symptom.date, ascending: true)
        ]
    )
    private var symptoms: FetchedResults<Symptom>

    var body: some View {

        let data = ChartDataService.buildData(symptoms: Array(symptoms))

        ScrollView {

            VStack(spacing: 16) {

                if data.isEmpty {
                    emptyState
                } else {
                    MoodChartView(data: data)
                    EnergyChartView(data: data)
                    CrampsChartView(data: data)
                }
            }
            .padding()
        }
        .background(LunaTheme.background.ignoresSafeArea())
        .navigationTitle(Loc.t("Insights"))
    }

    private var emptyState: some View {

        VStack(spacing: 16) {

            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 48))
                .foregroundColor(LunaTheme.accent.opacity(0.4))

            Text(Loc.t("No data yet"))
                .font(.title3)
                .bold()

            Text(Loc.t("Start logging symptoms daily and your trends will appear here."))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}
