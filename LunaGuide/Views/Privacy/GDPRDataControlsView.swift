import SwiftUI

/// GDPR data control section embedded in SettingsView.
struct GDPRDataControlsView: View {

    @State private var showDeleteConfirm = false
    @State private var showExportSheet = false
    @State private var exportText = ""
    @State private var isExporting = false
    @State private var isDeleting = false
    @State private var showPrivacyPolicy = false
    @State private var showDeletedConfirm = false

    @EnvironmentObject var router: AppRouter

    var body: some View {

        Section(header: Text("Your Data & Privacy")) {

            // Privacy policy
            Button {
                showPrivacyPolicy = true
            } label: {
                Label("Privacy Policy", systemImage: "doc.text")
            }

            // Export
            Button {
                exportData()
            } label: {
                if isExporting {
                    HStack {
                        ProgressView()
                        Text("Preparing export...")
                    }
                } else {
                    Label("Export my data", systemImage: "square.and.arrow.up")
                }
            }
            .disabled(isExporting)

            // Delete
            Button(role: .destructive) {
                showDeleteConfirm = true
            } label: {
                Label("Delete all my data", systemImage: "trash")
            }
        }
        .sheet(isPresented: $showPrivacyPolicy) {
            PrivacyPolicyView()
        }
        .sheet(isPresented: $showExportSheet) {
            ShareSheet(items: [exportText])
        }
        .alert("Delete all data?", isPresented: $showDeleteConfirm) {

            Button("Delete everything", role: .destructive) {
                deleteData()
            }
            Button("Cancel", role: .cancel) { }

        } message: {
            Text("This permanently deletes all your cycles, symptoms, and profile data from this device and our servers. This cannot be undone.")
        }
        .alert("Data deleted", isPresented: $showDeletedConfirm) {
            Button("OK") {
                // Reset onboarding so user can start fresh
                router.hasSeenOnboarding = false
            }
        } message: {
            Text("All your data has been deleted. Luna Guide will restart from the beginning.")
        }
    }

    // MARK: Actions

    private func exportData() {

        isExporting = true

        Task {
            exportText = await GDPRConsentManager.shared.exportDataSummary()
            isExporting = false
            showExportSheet = true
        }
    }

    private func deleteData() {

        isDeleting = true

        Task {
            await GDPRConsentManager.shared.deleteAllLocalData()
            isDeleting = false
            showDeletedConfirm = true
        }
    }
}

// MARK: - UIActivityViewController wrapper

struct ShareSheet: UIViewControllerRepresentable {

    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController,
                                context: Context) { }
}
