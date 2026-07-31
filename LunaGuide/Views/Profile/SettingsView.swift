import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var subscriptionManager: SubscriptionManager

    @State private var notificationsEnabled = true

    var body: some View {

        NavigationView {

            Form {

                // MARK: Notifications
                Section(header: Text(Loc.t("Notifications"))) {

                    Toggle(Loc.t("Enable Notifications"), isOn: $notificationsEnabled)
                        .tint(LunaTheme.accent)
                        .onChange(of: notificationsEnabled) { _, value in
                            if value {
                                NotificationManager.shared.requestPermission()
                                PushManager.shared.requestPermission()
                            }
                        }

                    Button(Loc.t("Send Test Notification")) {
                        NotificationManager.shared.scheduleNotification(
                            title: "Test 🌙",
                            body: "Luna Guide is working",
                            timeInterval: 5,
                            id: "test"
                        )
                    }
                    .foregroundColor(LunaTheme.accent)
                }

                // MARK: Memory
                Section(header: Text(Loc.t("Memory"))) {

                    Button(Loc.t("Reset learned patterns"), role: .destructive) {
                        MemoryStorage.reset()
                    }
                }

                // MARK: Apple Watch
                Section(header: Text("Apple Watch")) {

                    if WatchAvailability.shared.watchReady {

                        Label(Loc.t("Apple Watch connected"), systemImage: "applewatch")
                            .foregroundColor(.green)
                            .font(.subheadline)

                        WatchRequiredRow(
                            icon: "thermometer",
                            title: Loc.t("Wrist temperature"),
                            description: Loc.t("Used for ovulation accuracy.")
                        )
                        .opacity(1)

                        WatchRequiredRow(
                            icon: "moon.zzz.fill",
                            title: Loc.t("Sleep tracking"),
                            description: Loc.t("Refines your insights.")
                        )
                        .opacity(1)

                    } else {

                        WatchPromoCard()
                            .listRowInsets(EdgeInsets())
                            .padding(.vertical, 4)
                    }
                }

                // MARK: Language
                LanguagePackSection()

                GDPRDataControlsView()

                #if DEBUG
                // MARK: Developer (debug only — not visible in release builds)
                Section(header: Text("🛠 Developer")) {

                    Toggle(isOn: $subscriptionManager.isPro) {
                        Label(
                            subscriptionManager.isPro ? "Pro: ON" : "Pro: OFF",
                            systemImage: subscriptionManager.isPro ? "crown.fill" : "crown"
                        )
                    }
                    .tint(LunaTheme.lavender)

                    if subscriptionManager.isPro {
                        Text("Minden Pro funkció elérhető")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Toggle(isOn: Binding(
                        get: { PartnerModeService.shared.isMockMode },
                        set: { PartnerModeService.shared.isMockMode = $0 }
                    )) {
                        Label("Mock Partner Backend", systemImage: "person.2.badge.gearshape")
                    }
                    .tint(LunaTheme.sky)

                    if PartnerModeService.shared.isMockMode {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Backend nélkül tesztelhető:")
                                .font(.caption).bold()
                            Text("1. Home → Partner → \"Enable Partner Mode\"")
                                .font(.caption2)
                            Text("2. Kód megjelenik: **\(PartnerModeService.mockInviteCode)**")
                                .font(.caption2)
                            Text("3. Home → Partner View → írd be: \(PartnerModeService.mockInviteCode)")
                                .font(.caption2)
                        }
                        .foregroundColor(.secondary)
                        .padding(.vertical, 4)
                    }
                }
                #endif
            }
            .navigationTitle(Loc.t("Settings"))
            .lunaNavigationBar()

        }
    }
}
