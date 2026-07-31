import SwiftUI

struct RootView: View {

    @StateObject var router = AppRouter()

    // Observe the language so the whole content tree re-renders when it changes.
    // Without this, Loc.t(...) strings only update after an app restart.
    @StateObject private var language = LanguageManager.shared

    @AppStorage("luna_skip_preflight") private var skipPreflight = false

    var body: some View {

        Group {

            #if DEBUG
            let issues = LunaConfig.missingItems()
                .filter { !$0.contains("sentryDSN") }
            if !issues.isEmpty && !skipPreflight {

                NavigationView {
                    PreFlightCheckerView(issues: issues)
                }

            } else {
                mainFlow
            }

            #else
            mainFlow
            #endif
        }
        // Changing the active language gives the subtree a new identity, forcing
        // every Loc.t(...) label in the app to re-evaluate immediately — no restart.
        // Tab selection is preserved via @AppStorage in MainTabView.
        .id(language.current)
        .environmentObject(router)
        .environmentObject(SubscriptionManager.shared)
        .preferredColorScheme(.light)
        .task {
            await TokenManager.shared.registerIfNeeded()
            await LanguagePackManager.shared.refreshCurrentLanguage()
        }
    }

    @ViewBuilder
    private var mainFlow: some View {

        if GDPRConsentManager.shared.needsConsent {

            GDPRConsentView {
                // Consent recorded — now show onboarding
            }

        } else if !router.hasSeenOnboarding {

            OnboardingView()
                .environmentObject(router)

        } else {

            MainTabView()
                .environmentObject(router)
        }
    }
}
