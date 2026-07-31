import Foundation
import Combine
import UIKit

@MainActor
class PartnerModeViewModel: ObservableObject {

    @Published var isEnabled: Bool = PartnerModeService.shared.isEnabled
    @Published var inviteCode: String? = PartnerModeService.shared.storedInviteCode
    @Published var snapshot: PartnerSnapshot?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var partnerPhone: String = UserDefaults.standard.string(forKey: "luna_partner_phone") ?? ""

    // MARK: Primary user actions

    func enablePartnerMode(currentPhase: String, energyScore: Int) {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let code = try await PartnerModeService.shared.createPair()
                inviteCode = code
                isEnabled = true

                await PartnerModeService.shared.publishSnapshot(
                    phase: currentPhase,
                    energyScore: energyScore
                )

                PartnerNotificationService.scheduleDailyPartnerCheckIn(phase: currentPhase)
            } catch {
                errorMessage = "Could not enable Partner Mode. Check your connection."
            }
            isLoading = false
        }
    }

    func publishUpdate(phase: String, energyScore: Int) {
        Task {
            await PartnerModeService.shared.publishSnapshot(
                phase: phase,
                energyScore: energyScore
            )
        }
    }

    // MARK: Partner actions

    func joinWithCode(_ code: String) {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                try await PartnerModeService.shared.joinPair(inviteCode: code)
                isEnabled = true
                await refreshSnapshot()
            } catch {
                errorMessage = "Invalid or already used invite code."
            }
            isLoading = false
        }
    }

    func refreshSnapshot() async {
        snapshot = await PartnerModeService.shared.fetchSnapshot()
    }

    // MARK: Disconnect

    func disconnect() {
        Task {
            await PartnerModeService.shared.disconnect()
            isEnabled = false
            inviteCode = nil
            snapshot = nil
        }
    }

    // MARK: Quick call

    func callPartner() {
        let cleaned = partnerPhone
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
        guard !cleaned.isEmpty,
              let url = URL(string: "tel://\(cleaned)") else { return }
        UIApplication.shared.open(url)
    }

}
