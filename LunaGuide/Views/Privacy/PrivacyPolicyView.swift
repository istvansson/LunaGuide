import SwiftUI

/// Full privacy policy shown in-app.
/// App Store requires that apps have an accessible privacy policy.
/// This view also satisfies the "accessible from the app" requirement.
struct PrivacyPolicyView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {

        NavigationView {

            ScrollView {

                VStack(alignment: .leading, spacing: 20) {

                    Text("Last updated: May 2026")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    policySection(
                        title: "1. Who we are",
                        body: "Luna Guide is operated as an independent app. For privacy enquiries, contact privacy@lunaguide.app."
                    )

                    policySection(
                        title: "2. Data we collect and why",
                        body: """
Cycle data (start dates, length): stored locally on your device only. Used to calculate phases and predictions.

Symptom and mood logs: stored locally on your device only. Used for insights and pattern detection.

Partner Mode data: your current cycle phase (not your symptoms or dates) is stored on our server when you enable Partner Mode. It is deleted when you disconnect.

Community contributions: submitted anonymously. We store only the cycle phase bucket (e.g. "25–28 days") and selected categories — not your exact cycle length or any identifying information.

Referral codes: a randomly generated code tied to an anonymous device ID. No personal data linked.

Crash reports (if enabled): anonymous technical error logs sent to Sentry. No health data included.
"""
                    )

                    policySection(
                        title: "3. Legal basis (GDPR Art. 6)",
                        body: "We process your data based on your explicit consent (Art. 6(1)(a)), given when you first open the app. You may withdraw consent at any time by deleting all your data."
                    )

                    policySection(
                        title: "4. Data retention",
                        body: "Local device data: retained until you delete it or uninstall the app.\nPartner Mode server data: deleted within 24 hours of disconnecting.\nCommunity contributions: retained for 90 days, then automatically deleted.\nCrash reports: retained for 30 days."
                    )

                    policySection(
                        title: "5. Your rights (GDPR)",
                        body: """
Right of access: export your data via Profile → Settings → Export my data.
Right to erasure: delete all data via Profile → Settings → Delete all my data.
Right to portability: the export function provides your data in plain text format.
Right to withdraw consent: delete your data at any time.
Right to lodge a complaint: you may contact your national data protection authority.
"""
                    )

                    policySection(
                        title: "6. Data transfers",
                        body: "Our backend is hosted on Railway (US-based servers, EU region available on request). We rely on Standard Contractual Clauses for any transfer of data outside the EU."
                    )

                    policySection(
                        title: "7. Children",
                        body: "Luna Guide is not intended for users under 13. We do not knowingly collect data from children."
                    )

                    policySection(
                        title: "8. Changes to this policy",
                        body: "Material changes will be notified in-app. The version number displayed at the top of this policy will increment. You will be asked to re-confirm consent for significant changes."
                    )

                    policySection(
                        title: "9. Contact",
                        body: "For any privacy-related requests: privacy@lunaguide.app\n\nResponse time: within 30 days as required by GDPR."
                    )
                }
                .padding(20)
            }
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func policySection(title: String, body: String) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline)
                .bold()

            Text(body)
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
    }
}
