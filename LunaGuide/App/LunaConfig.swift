import Foundation

/// ─────────────────────────────────────────────────────────────────────────────
/// LunaGuide – Konfiguráció
///
/// TÖLTSD KI EZEKET MIELŐTT TESZTELED AZ APPOT.
/// Minden placeholder egy helyen van — nem kell keresgélni.
/// ─────────────────────────────────────────────────────────────────────────────

enum LunaConfig {

    // MARK: ─── Backend ────────────────────────────────────────────────────────
    //
    // 1. Telepítsd a backendet Railway-re (lásd: LunaGuideBackend/BACKEND_SETUP.md)
    // 2. Railway ad egy URL-t — azt másold ide.
    // 3. Az appSecret-et te találod ki — bármilyen random string.
    //    UGYANEZT kell beírni a szerver .env fájlba APP_SECRET= értékként.

    static let backendURL    = "https://your-lunaguide-backend.railway.app"
    static let appSecret     = "CSERE_LE_EGY_RANDOM_STRINGRE"

    // MARK: ─── StoreKit (előfizetés) ─────────────────────────────────────────
    //
    // Fejlesztői teszteléshez:
    //   1. File → New → StoreKit Configuration File → Products.storekit
    //   2. Add hozzá: lunaguide_pro_monthly és lunaguide_pro_yearly
    //   3. Edit Scheme → Run → Options → StoreKit Configuration: Products.storekit
    //
    // Éles App Store release előtt:
    //   App Store Connect → My Apps → Luna Guide → In-App Purchases
    //   → Create ugyanezekkel az ID-kkal.

    static let proMonthlyProductID = "lunaguide_pro_monthly"
    static let proYearlyProductID  = "lunaguide_pro_yearly"

    // MARK: ─── Konfiguráció ellenőrzés ───────────────────────────────────────

    /// Debug módban figyelmeztet ha valami nincs kitöltve.
    static func validate() {
        #if DEBUG
        let issues = missingItems()
        if !issues.isEmpty {
            print("""

            ╔══════════════════════════════════════════════╗
            ║  ⚠️  LUNA GUIDE — KONFIGURÁCIÓ HIÁNYZIK      ║
            ╠══════════════════════════════════════════════╣
            """)
            issues.forEach { print("║  ❌  \($0)") }
            print("""
            ╠══════════════════════════════════════════════╣
            ║  Töltsd ki a LunaConfig.swift fájlban        ║
            ╚══════════════════════════════════════════════╝
            """)
        } else {
            print("✅ LunaConfig: minden konfiguráció rendben.")
        }
        #endif
    }


    // MARK: ─── Sentry (crash reporting) ──────────────────────────────────────
    //
    // Ingyenes fiók: https://sentry.io → New Project → Apple → iOS
    // A DSN-t a Project Settings → Client Keys menüpont alatt találod.
    // Ha nincs beállítva, a crash reporter egyszerűen nem indul el.

    static let sentryDSN = "https://YOUR_KEY@oXXXXXX.ingest.sentry.io/XXXXXXX"

    static var sentryConfigured: Bool {
        !sentryDSN.contains("YOUR_KEY")
    }

    static func missingItems() -> [String] {
        var issues: [String] = []

        if backendURL.contains("your-lunaguide") {
            issues.append("backendURL nincs beállítva (Railway URL)")
        }
        if appSecret.contains("CSERE_LE") {
            issues.append("appSecret nincs beállítva")
        }
        if sentryDSN.contains("YOUR_KEY") {
            issues.append("sentryDSN nincs beállítva — crash reporting kikapcsolva (nem kötelező induláshoz)")
        }

        return issues
    }

    /// True ha a backend URL már ki van töltve (nem placeholder).
    static var backendConfigured: Bool {
        !backendURL.contains("your-lunaguide")
    }

}
