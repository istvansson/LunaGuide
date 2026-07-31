import SwiftUI
import CoreData

struct ExportReportView: View {

    @FetchRequest(sortDescriptors: [])
    private var symptoms: FetchedResults<Symptom>

    @FetchRequest(sortDescriptors: [])
    private var cycles: FetchedResults<Cycle>

    @State private var pdfData: Data?

    var body: some View {

        ScrollView {

            VStack(spacing: 20) {

                // Header
                VStack(spacing: 8) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 48))
                        .foregroundColor(LunaTheme.accent)

                    Text(Loc.t("Doctor Report") + " 📄")
                        .font(.title2)
                        .bold()

                    Text(Loc.t("Export your cycle & symptom summary as a PDF to share with your doctor."))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(LunaTheme.accent.opacity(0.07))
                .cornerRadius(16)

                // Stats
                HStack(spacing: 12) {
                    statPill(label: Loc.t("Cycles logged"), value: "\(cycles.count)")
                    statPill(label: Loc.t("Symptom days"), value: "\(symptoms.count)")
                }

                Button {
                    exportPDF()
                } label: {
                    Label(Loc.t("Generate PDF"), systemImage: "arrow.down.doc.fill")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
                .tint(LunaTheme.accent)

                if let pdfData {
                    ShareLink(
                        item: pdfData,
                        preview: SharePreview(
                            "Luna Report",
                            image: Image(systemName: "doc")
                        )
                    ) {
                        Label(Loc.t("Share Report"), systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.bordered)
                    .tint(LunaTheme.accent)
                }
            }
            .padding()
        }
        .background(LunaTheme.background.ignoresSafeArea())
        .navigationTitle(Loc.t("Export"))
    }

    private func statPill(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .bold()
                .foregroundColor(LunaTheme.accent)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(LunaTheme.card)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    func exportPDF() {
        pdfData = PDFExportService.generateReport(
            symptoms: Array(symptoms),
            cycles: Array(cycles)
        )
    }
}
