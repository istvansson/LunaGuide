import SwiftUI
import CoreData

struct ProfileView: View {

    @State private var inviteCode = ReferralManager.generateCode()
    @StateObject private var cycleVM = CycleViewModel()

    var body: some View {

        NavigationView {

            ScrollView {

                VStack(spacing: 16) {

                    statsRow

                    sectionCard(title: Loc.t("Diet"), icon: "fork.knife") {
                        DietSelectionView()
                    }

                    sectionCard(title: Loc.t("Community"), icon: "person.2.fill") {
                        profileLink(Loc.t("Community") + " 👥", destination: CycleTwinView(currentPhase: cycleVM.currentPhase))
                    }

                    sectionCard(title: Loc.t("Partner Mode"), icon: "heart.fill") {
                        VStack(spacing: 0) {
                            profileLink(Loc.t("Partner settings 💙"), destination: PartnerModeSettingsView(
                                currentPhase: cycleVM.currentPhase,
                                energyScore: cycleVM.currentDay
                            ))
                            Divider().padding(.leading, 16)
                            profileLink(Loc.t("Partner view"), destination: PartnerView())
                            Divider().padding(.leading, 16)
                            profileLink(Loc.t("Shared grocery list 🛒"), destination: SharedGroceryView())
                        }
                    }

                    sectionCard(title: Loc.t("Reports & Charts"), icon: "chart.bar.fill") {
                        VStack(spacing: 0) {
                            profileLink(
                                Loc.t("Doctor Report"),
                                destination: FeatureGate.canExportPDF()
                                    ? AnyView(ExportReportView())
                                    : AnyView(VStack { PaywallPreviewCard(); Spacer() }.padding())
                            )
                            Divider().padding(.leading, 16)
                            profileLink(
                                Loc.t("Symptom Trends"),
                                destination: FeatureGate.canAccessCharts()
                                    ? AnyView(SymptomChartsView())
                                    : AnyView(VStack { PaywallPreviewCard(); Spacer() }.padding())
                            )
                        }
                    }

                    inviteCard

                    sectionCard(title: Loc.t("App"), icon: "gearshape.fill") {
                        VStack(spacing: 0) {
                            profileLink(Loc.t("Settings"), destination: SettingsView())
                            Divider().padding(.leading, 16)
                            profileLink(Loc.t("Upgrade to Pro 💎"), destination: PaywallView()
                                .onAppear {
                                    AnalyticsManager.shared.track(event: AnalyticsEvents.paywallShown)
                                }
                            )
                        }
                    }
                }
                .padding()
            }
            .background(LunaTheme.background.ignoresSafeArea())
            .navigationTitle(Loc.t("Profile"))
            .lunaNavigationBar()
        }
    }

    // MARK: Stats row

    private var statsRow: some View {

        HStack(spacing: 12) {

            statPill(
                icon: "calendar",
                label: Loc.t("Cycle day"),
                value: "\(cycleVM.currentDay)"
            )

            statPill(
                icon: "moon.circle.fill",
                label: Loc.t("Phase"),
                value: Loc.t(cycleVM.currentPhase)
            )
        }
    }

    private func statPill(icon: String, label: String, value: String) -> some View {

        HStack(spacing: 10) {

            Image(systemName: icon)
                .foregroundColor(LunaTheme.accent)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .bold()
            }

            Spacer()
        }
        .padding(12)
        .background(LunaTheme.card)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        .frame(maxWidth: .infinity)
    }

    // MARK: Section card

    private func sectionCard<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {

        VStack(alignment: .leading, spacing: 0) {

            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(LunaTheme.accent)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            content()
        }
        .background(LunaTheme.card)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    private func profileLink<D: View>(_ title: String, destination: D) -> some View {
        NavigationLink(destination: destination) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 13)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.trailing, 16)
            }
        }
    }

    // MARK: Invite card

    private var inviteCard: some View {

        VStack(alignment: .leading, spacing: 8) {

            Label(Loc.t("Invite Friends"), systemImage: "gift.fill")
                .font(.subheadline)
                .bold()
                .foregroundColor(LunaTheme.accent)

            Text(Loc.t("Share Luna with friends and earn Pro features."))
                .font(.caption)
                .foregroundColor(.secondary)

            HStack {
                Text(Loc.t("Your code:"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(inviteCode)
                    .font(.system(.body, design: .monospaced))
                    .bold()
                    .foregroundColor(LunaTheme.accent)
            }
            .padding(10)
            .background(LunaTheme.accent.opacity(0.07))
            .cornerRadius(10)
        }
        .padding()
        .background(LunaTheme.card)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}
