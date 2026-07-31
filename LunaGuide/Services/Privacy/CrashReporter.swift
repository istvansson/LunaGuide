import Foundation

/// Lightweight wrapper around Sentry crash reporting.
///
/// HOW TO INSTALL SENTRY:
/// 1. File → Add Package Dependencies
/// 2. URL: https://github.com/getsentry/sentry-cocoa
/// 3. Version: Up to Next Major from 8.0.0
/// 4. Add to: LunaGuide target
///
/// Then uncomment the Sentry imports below.
class CrashReporter {

    static func start() {

        guard LunaConfig.sentryConfigured else {
            print("ℹ️ Sentry DSN not configured — crash reporting disabled.")
            return
        }

        // ── Uncomment after adding the Sentry Swift Package ──────────────────
        //
        // import Sentry
        //
        // SentrySDK.start { options in
        //     options.dsn = LunaConfig.sentryDSN
        //
        //     // Never send personal health data to Sentry
        //     options.beforeSend = { event in
        //         // Strip any request bodies (could contain cycle data)
        //         event.request = nil
        //         return event
        //     }
        //
        //     // Only capture crashes and errors, not performance data
        //     options.enableAutoPerformanceTracing = false
        //     options.enableCrashHandler = true
        //
        //     // Don't attach screenshots (could show health data)
        //     options.attachScreenshot = false
        //
        //     // Debug info in development only
        //     options.debug = false
        //
        //     #if DEBUG
        //     options.environment = "development"
        //     #else
        //     options.environment = "production"
        //     #endif
        // }
        //
        // ─────────────────────────────────────────────────────────────────────

        print("✅ CrashReporter ready (uncomment Sentry SDK to activate)")
    }

    /// Manually capture a non-fatal error with context.
    static func capture(error: Error, context: String? = nil) {

        guard LunaConfig.sentryConfigured else { return }

        // import Sentry
        // SentrySDK.capture(error: error)

        print("CrashReporter: \(context ?? "") — \(error.localizedDescription)")
    }

    /// Log a breadcrumb for debugging context (no PII).
    static func breadcrumb(_ message: String) {

        guard LunaConfig.sentryConfigured else { return }

        // import Sentry
        // let crumb = Breadcrumb()
        // crumb.message = message
        // crumb.level = .info
        // SentrySDK.addBreadcrumb(crumb)
    }
}
