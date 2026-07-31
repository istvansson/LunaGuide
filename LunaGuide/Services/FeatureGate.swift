import Foundation

@MainActor
class FeatureGate {

    // MARK: Pro features

    static func canAccessCharts() -> Bool {
        SubscriptionManager.shared.isPro
    }

    static func canExportPDF() -> Bool {
        SubscriptionManager.shared.isPro
    }

    // MARK: Free user limits

    /// Free users see at most the last 7 days of history.
    static let freeHistoryDayLimit = 7

    /// Returns the cutoff date that free users are allowed to see.
    /// Pro users get `Date.distantPast` (no limit).
    static func historyCutoffDate() -> Date {
        if SubscriptionManager.shared.isPro {
            return .distantPast
        }
        return Calendar.current.date(
            byAdding: .day,
            value: -freeHistoryDayLimit,
            to: Date()
        ) ?? .distantPast
    }

    // MARK: Unlock moments (psychology-driven paywall triggers)

    /// Returns true when the current insight is "interesting enough" that
    /// showing a soft paywall here is more likely to convert than a generic prompt.
    static func shouldShowUnlockMoment(for insight: InsightExplanation?) -> Bool {
        guard let insight else { return false }
        guard !SubscriptionManager.shared.isPro else { return false }

        // Severity 2+ means we have a non-trivial signal — that's the "wow moment".
        return insight.severity >= 2
    }
}
