import SwiftUI

struct MainTabView: View {

    // Persisted so the selected tab survives the language-change rebuild.
    // (RootView re-ids the whole tree on language switch — without this the
    // user would be bounced back to the first tab every time they switch language.)
    @AppStorage("luna_selected_tab") private var selection = 0

    var body: some View {

        TabView(selection: $selection) {

            HomeDashboardView()
                .tabItem {
                    Label(Loc.t("Home"), systemImage: "house.fill")
                }
                .tag(0)

            NavigationView {
                SymptomChartsView()
            }
            .tabItem {
                Label(Loc.t("Insights"), systemImage: "chart.line.uptrend.xyaxis")
            }
            .tag(1)

            LifestyleView()
                .tabItem {
                    Label(Loc.t("Lifestyle"), systemImage: "leaf.fill")
                }
                .tag(2)

            ProfileView()
                .tabItem {
                    Label(Loc.t("Profile"), systemImage: "person.fill")
                }
                .tag(3)
        }
        .tint(LunaTheme.mint)
        .onAppear {
            AnalyticsManager.shared.track(event: AnalyticsEvents.appOpen)
            RetentionManager.markActiveUser()

            ChurnPushService.sendIfNeeded(
                daysInactive: RetentionManager.daysSinceLastActive()
            )
        }
    }
}
