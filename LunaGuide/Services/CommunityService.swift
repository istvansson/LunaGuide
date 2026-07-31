import Foundation

class CommunityService {

    // MARK: Submit "what helped"

    static func submit(
        phase: String,
        cycleLength: Int,
        categories: [ContributionCategory],
        note: String?
    ) async throws {

        let deviceId = PartnerModeService.shared.deviceId

        let body: [String: Any] = [
            "deviceId": deviceId,
            "phase": phase,
            "cycleLength": cycleLength,
            "categories": categories.map { $0.rawValue },
            "note": note ?? ""
        ]

        let _: StatusResponse = try await BackendService.shared.request(
            path: "/community/submit",
            method: "POST",
            body: body
        )
    }

    // MARK: Fetch aggregated insights

    static func fetchInsights(
        phase: String,
        cycleLength: Int
    ) async throws -> CommunityInsights {

        return try await BackendService.shared.request(
            path: "/community/insights?phase=\(phase.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? phase)&cycleLength=\(cycleLength)"
        )
    }

    // MARK: Persistence — track if user already submitted today

    private static let submittedKey = "luna_community_submitted_date"

    static var hasSubmittedToday: Bool {
        guard let stored = UserDefaults.standard.string(forKey: submittedKey) else {
            return false
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return stored == formatter.string(from: Date())
    }

    static func markSubmittedToday() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        UserDefaults.standard.set(formatter.string(from: Date()), forKey: submittedKey)
    }
}
