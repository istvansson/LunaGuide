import Foundation
import CoreData

/// Tracks whether the user has given explicit data processing consent.
/// Required under GDPR for apps available in the EU/EEA.
class GDPRConsentManager {

    static let shared = GDPRConsentManager()

    private let consentKey    = "luna_gdpr_consent_given"
    private let consentDateKey = "luna_gdpr_consent_date"
    private let consentVersionKey = "luna_gdpr_consent_version"

    /// Increment this whenever the privacy policy changes materially.
    /// Users who consented to an older version will be shown the dialog again.
    static let currentPolicyVersion = 1

    // MARK: - State

    var hasConsented: Bool {
        get { UserDefaults.standard.bool(forKey: consentKey) }
    }

    var consentedPolicyVersion: Int {
        UserDefaults.standard.integer(forKey: consentVersionKey)
    }

    /// True if the user needs to see the consent screen.
    var needsConsent: Bool {
        !hasConsented || consentedPolicyVersion < Self.currentPolicyVersion
    }

    // MARK: - Record consent

    func recordConsent() {
        UserDefaults.standard.set(true, forKey: consentKey)
        UserDefaults.standard.set(Date(), forKey: consentDateKey)
        UserDefaults.standard.set(Self.currentPolicyVersion, forKey: consentVersionKey)
    }

    // MARK: - Data deletion

    /// Deletes all local user data from CoreData and UserDefaults.
    /// Called when the user requests data deletion under GDPR Article 17.
    func deleteAllLocalData() async {

        let context = PersistenceController.shared.container.viewContext

        await context.perform {

            // Delete all cycles
            let cycleReq: NSFetchRequest<NSFetchRequestResult> = Cycle.fetchRequest()
            let cycleDelete = NSBatchDeleteRequest(fetchRequest: cycleReq)
            _ = try? context.execute(cycleDelete)

            // Delete all symptoms
            let symptomReq: NSFetchRequest<NSFetchRequestResult> = Symptom.fetchRequest()
            let symptomDelete = NSBatchDeleteRequest(fetchRequest: symptomReq)
            _ = try? context.execute(symptomDelete)

            // Delete user profile
            let profileReq: NSFetchRequest<NSFetchRequestResult> = UserProfile.fetchRequest()
            let profileDelete = NSBatchDeleteRequest(fetchRequest: profileReq)
            _ = try? context.execute(profileDelete)

            // Delete recipes
            let recipeReq: NSFetchRequest<NSFetchRequestResult> = Recipe.fetchRequest()
            let recipeDelete = NSBatchDeleteRequest(fetchRequest: recipeReq)
            _ = try? context.execute(recipeDelete)

            try? context.save()
        }

        // Clear UserDefaults (keep device ID for backend cleanup)
        let deviceId = PartnerModeService.shared.deviceId

        let domain = Bundle.main.bundleIdentifier ?? ""
        UserDefaults.standard.removePersistentDomain(forName: domain)

        // Disconnect partner pair on backend
        if let pairId = UserDefaults.standard.string(forKey: "luna_partner_pair_id") {
            try? await BackendService.shared.disconnectPartner(
                pairId: pairId,
                deviceId: deviceId
            )
        }

        CrashReporter.breadcrumb("User requested data deletion")
    }

    // MARK: - Data export

    /// Builds a human-readable summary of all stored data.
    /// Returned as a String for sharing via ShareSheet (PDF, email, etc.)
    func exportDataSummary() async -> String {

        let context = PersistenceController.shared.container.viewContext
        var lines: [String] = []

        lines.append("═══════════════════════════════════")
        lines.append("LUNA GUIDE — YOUR PERSONAL DATA")
        lines.append("Exported: \(Date().formatted(date: .long, time: .shortened))")
        lines.append("═══════════════════════════════════\n")

        await context.perform {

            // Profile
            let profileReq: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
            if let profile = try? context.fetch(profileReq).first {
                lines.append("── PROFILE ──────────────────────────")
                if let birth = profile.birthDate {
                    lines.append("Birth year: \(Calendar.current.component(.year, from: birth))")
                }
                lines.append("Cycle length: \(profile.cycleLength) days")
                lines.append("Period length: \(profile.periodLength) days")
                lines.append("Goal: \(profile.goal ?? "not set")")
                lines.append("Diet: \(profile.dietType ?? "not set")\n")
            }

            // Cycles
            let cycleReq: NSFetchRequest<Cycle> = Cycle.fetchRequest()
            cycleReq.sortDescriptors = [NSSortDescriptor(keyPath: \Cycle.startDate, ascending: true)]
            if let cycles = try? context.fetch(cycleReq), !cycles.isEmpty {
                lines.append("── CYCLE HISTORY (\(cycles.count) entries) ───")
                for cycle in cycles {
                    if let date = cycle.startDate {
                        lines.append("• \(date.formatted(date: .abbreviated, time: .omitted)) — \(cycle.length) day cycle")
                    }
                }
                lines.append("")
            }

            // Symptoms
            let symptomReq: NSFetchRequest<Symptom> = Symptom.fetchRequest()
            symptomReq.sortDescriptors = [NSSortDescriptor(keyPath: \Symptom.date, ascending: true)]
            if let symptoms = try? context.fetch(symptomReq), !symptoms.isEmpty {
                lines.append("── SYMPTOM LOG (\(symptoms.count) entries) ────")
                for s in symptoms.suffix(30) {     // last 30 for brevity
                    if let date = s.date {
                        lines.append("• \(date.formatted(date: .abbreviated, time: .omitted)) — mood: \(s.mood)/5  energy: \(s.energy)/5")
                    }
                }
                if symptoms.count > 30 {
                    lines.append("  (showing last 30 of \(symptoms.count) entries)")
                }
                lines.append("")
            }
        }

        lines.append("── DATA STORAGE ─────────────────────")
        lines.append("All cycle and symptom data is stored locally on your device.")
        lines.append("Partner mode data (phase snapshot) is stored on our server and deleted when you disconnect.")
        lines.append("Community contributions are stored anonymously — they cannot be linked back to you.\n")

        lines.append("── YOUR RIGHTS (GDPR) ───────────────")
        lines.append("Right to erasure: Profile → Settings → Delete all my data")
        lines.append("Right to portability: Profile → Settings → Export my data")
        lines.append("Contact: privacy@lunaguide.app\n")

        lines.append("═══════════════════════════════════")
        lines.append("End of data export")

        return lines.joined(separator: "\n")
    }
}
