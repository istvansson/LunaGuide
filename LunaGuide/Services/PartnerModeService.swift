import Foundation

/// Partner mode sync via the Luna Guide backend.
/// Replaces the previous iCloud KV Store approach —
/// now works between two completely separate Apple IDs.
class PartnerModeService {

    static let shared = PartnerModeService()

    // MARK: Persisted state (UserDefaults)

    private let pairIdKey = "luna_partner_pair_id"
    private let inviteCodeKey = "luna_partner_invite_code"
    private let isEnabledKey = "luna_partner_mode_enabled"
    private let roleKey = "luna_partner_role"     // "primary" or "partner"

    // MARK: Debug mock mode (DEBUG builds only)
    // When enabled, all backend calls are replaced by local UserDefaults storage
    // so partner mode can be tested on a single device without a running server.

    #if DEBUG
    static let mockInviteCode = "LUNA01"
    private static let mockPairId = "mock-pair-debug-local"
    private static let mockSnapshotKey = "luna_mock_snapshot_data"

    var isMockMode: Bool {
        get { UserDefaults.standard.bool(forKey: "luna_debug_mock_partner") }
        set { UserDefaults.standard.set(newValue, forKey: "luna_debug_mock_partner") }
    }

    private var mockSnapshot: PartnerSnapshot? {
        get {
            guard let data = UserDefaults.standard.data(forKey: Self.mockSnapshotKey),
                  let snap = try? JSONDecoder().decode(PartnerSnapshot.self, from: data)
            else { return nil }
            return snap
        }
        set {
            if let snap = newValue,
               let data = try? JSONEncoder().encode(snap) {
                UserDefaults.standard.set(data, forKey: Self.mockSnapshotKey)
            }
        }
    }
    #endif

    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: isEnabledKey) }
        set { UserDefaults.standard.set(newValue, forKey: isEnabledKey) }
    }

    var storedPairId: String? {
        get { UserDefaults.standard.string(forKey: pairIdKey) }
        set { UserDefaults.standard.set(newValue, forKey: pairIdKey) }
    }

    var storedInviteCode: String? {
        get { UserDefaults.standard.string(forKey: inviteCodeKey) }
        set { UserDefaults.standard.set(newValue, forKey: inviteCodeKey) }
    }

    /// A stable device identifier — used to identify this device to the backend.
    var deviceId: String {
        if let existing = UserDefaults.standard.string(forKey: "luna_device_id") {
            return existing
        }
        let new = UUID().uuidString
        UserDefaults.standard.set(new, forKey: "luna_device_id")
        return new
    }

    // MARK: Primary user — create a pair

    func createPair() async throws -> String {
        #if DEBUG
        if isMockMode {
            storedPairId = Self.mockPairId
            storedInviteCode = Self.mockInviteCode
            isEnabled = true
            UserDefaults.standard.set("primary", forKey: roleKey)
            return Self.mockInviteCode
        }
        #endif

        let response = try await BackendService.shared.createPartnerPair(deviceId: deviceId)

        storedPairId = response.pairId
        storedInviteCode = response.inviteCode
        isEnabled = true

        UserDefaults.standard.set("primary", forKey: roleKey)

        return response.inviteCode
    }

    // MARK: Partner — join using an invite code

    func joinPair(inviteCode: String) async throws {
        #if DEBUG
        if isMockMode {
            storedPairId = Self.mockPairId
            isEnabled = true
            UserDefaults.standard.set("partner", forKey: roleKey)
            return
        }
        #endif

        let response = try await BackendService.shared.joinPartnerPair(
            inviteCode: inviteCode,
            deviceId: deviceId
        )

        storedPairId = response.pairId
        isEnabled = true

        UserDefaults.standard.set("partner", forKey: roleKey)
    }

    // MARK: Primary — publish snapshot

    func publishSnapshot(phase: String, energyScore: Int) async {

        guard isEnabled, let pairId = storedPairId else { return }

        let snapshot = PartnerSnapshot.build(phase: phase, energyScore: energyScore)

        #if DEBUG
        if isMockMode {
            mockSnapshot = snapshot
            return
        }
        #endif

        do {
            try await BackendService.shared.publishPartnerSnapshot(
                pairId: pairId,
                snapshot: snapshot
            )
        } catch {
            print("Partner snapshot publish error:", error)
        }
    }

    // MARK: Partner — fetch latest snapshot

    func fetchSnapshot() async -> PartnerSnapshot? {

        guard let pairId = storedPairId else { return nil }

        #if DEBUG
        if isMockMode {
            // Return the locally stored snapshot, or a sensible default if none published yet.
            return mockSnapshot ?? PartnerSnapshot.build(phase: "Ovulation", energyScore: 4)
        }
        #endif

        do {
            let response = try await BackendService.shared.fetchPartnerSnapshot(pairId: pairId)

            let description = response.phaseDescription.isEmpty
                ? PartnerSnapshot.defaultDescription(for: response.phase)
                : response.phaseDescription

            return PartnerSnapshot(
                phase: response.phase,
                phaseEmoji: response.phaseEmoji,
                partnerTip: response.partnerTip,
                energyLevel: response.energyLevel,
                phaseDescription: description,
                timestamp: ISO8601DateFormatter().date(from: response.updatedAt) ?? Date()
            )
        } catch {
            print("Partner snapshot fetch error:", error)
            return nil
        }
    }

    // MARK: Disconnect

    func disconnect() async {

        #if DEBUG
        if isMockMode {
            UserDefaults.standard.removeObject(forKey: Self.mockSnapshotKey)
            storedPairId = nil
            storedInviteCode = nil
            isEnabled = false
            UserDefaults.standard.removeObject(forKey: roleKey)
            return
        }
        #endif

        guard let pairId = storedPairId else { return }

        do {
            try await BackendService.shared.disconnectPartner(
                pairId: pairId,
                deviceId: deviceId
            )
        } catch {
            print("Disconnect error:", error)
        }

        storedPairId = nil
        storedInviteCode = nil
        isEnabled = false
        UserDefaults.standard.removeObject(forKey: roleKey)
    }
}
