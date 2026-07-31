import SwiftUI
import StoreKit

struct PaywallView: View {

    @EnvironmentObject var subscription: SubscriptionManager
    @State private var showError = false
    @State private var errorMessage = ""

    private var features: [(icon: String, title: String, subtitle: String, start: Color, end: Color)] {[
        ("bell.fill",      Loc.t("Smart Reminders"), Loc.t("Personalised at the right time"),  Color(hex: 0x8EC8EA), Color(hex: 0xC0E4F8)),
        ("chart.bar.fill", Loc.t("Advanced Charts"),  Loc.t("Trends across all your data"),    Color(hex: 0x7DCECB), Color(hex: 0xB4E4E2)),
        ("doc.fill",       Loc.t("Doctor Export"),    Loc.t("Professional PDF reports"),       Color(hex: 0xF4A7BD), Color(hex: 0xFDD0DF)),
        ("heart.fill",     Loc.t("Partner Mode"),     Loc.t("Share your cycle with loved ones"), Color(hex: 0xD4B2E2), Color(hex: 0xEEDDF8)),
    ]}

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {

                heroHeader
                featureGrid
                if !subscription.isPro { ctaSection }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(LunaTheme.background.ignoresSafeArea())
        .navigationTitle(subscription.isPro ? Loc.t("You're Pro 💎") : Loc.t("Go Pro"))
        .navigationBarTitleDisplayMode(.inline)
        .lunaNavigationBar()
        .alert(Loc.t("Purchase failed"), isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Hero header

    private var heroHeader: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0x7DCECB), Color(hex: 0x9EDED6), Color(hex: 0xC5ECEB)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 160)

                Ellipse()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: 220, height: 80)
                    .offset(y: 40)

                VStack(spacing: 8) {
                    Image(systemName: subscription.isPro ? "checkmark.seal.fill" : "sparkles")
                        .font(.system(size: 36))
                        .foregroundColor(.white)

                    Text(subscription.isPro
                         ? Loc.t("All features unlocked!")
                         : Loc.t("What can you do today?"))
                        .font(.title3.bold())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    if !subscription.isPro {
                        Text(Loc.t("7-day free trial · cancel anytime"))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.85))
                    }
                }
            }
            .shadow(color: LunaTheme.mint.opacity(0.30), radius: 16, x: 0, y: 8)
        }
        .padding(.top, 8)
    }

    // MARK: - Feature grid

    private var featureGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
            spacing: 12
        ) {
            ForEach(features, id: \.title) { f in
                VStack(alignment: .leading, spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(RadialGradient(
                                colors: [f.start, f.end],
                                center: .center, startRadius: 2, endRadius: 38
                            ))
                            .frame(width: 48, height: 48)
                        Image(systemName: f.icon)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                    Text(f.title)
                        .font(.subheadline.bold())
                        .foregroundColor(LunaTheme.textPrimary)
                    Text(f.subtitle)
                        .font(.caption)
                        .foregroundColor(LunaTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(LunaTheme.card)
                        .shadow(color: f.start.opacity(0.18), radius: 8, x: 0, y: 3)
                )
            }
        }
    }

    // MARK: - CTA

    private var ctaSection: some View {
        VStack(spacing: 14) {
            Button {
                Task { await triggerPurchase() }
            } label: {
                ZStack {
                    Text(Loc.t("Unlock Pro — 7 days free"))
                        .opacity(subscription.isLoading ? 0 : 1)
                    if subscription.isLoading { ProgressView().tint(.white) }
                }
            }
            .buttonStyle(LunaPrimaryButtonStyle(tint: LunaTheme.accent))
            .disabled(subscription.isLoading)

            Text(Loc.t("Cancel anytime · Billed monthly after trial"))
                .font(.caption2)
                .foregroundColor(LunaTheme.textSecondary)

            Button {
                Task { await triggerRestore() }
            } label: {
                Text(Loc.t("Restore Purchases"))
                    .font(.footnote)
                    .foregroundColor(LunaTheme.mint)
            }
            .disabled(subscription.isLoading)
        }
    }

    private func triggerPurchase() async {
        do { _ = try await subscription.purchase() }
        catch { errorMessage = error.localizedDescription; showError = true }
    }

    private func triggerRestore() async {
        do { try await subscription.restorePurchases() }
        catch { errorMessage = error.localizedDescription; showError = true }
    }
}
