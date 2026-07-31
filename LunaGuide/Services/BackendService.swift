import Foundation

// MARK: - Backend error types

enum BackendError: LocalizedError {
    case notConfigured
    case unauthorized
    case rateLimited
    case serverError(Int)
    case decodingFailed
    case timeout

    var errorDescription: String? {
        switch self {
        case .notConfigured:      return "Server not configured. Set backendURL in LunaConfig."
        case .unauthorized:       return "Authentication failed. Please restart the app."
        case .rateLimited:        return "Too many requests. Please slow down."
        case .serverError(let c): return "Server error (\(c)). Please try again."
        case .decodingFailed:     return "Unexpected server response format."
        case .timeout:            return "Request timed out. Check your connection."
        }
    }
}

// MARK: - Service

class BackendService {

    static let shared = BackendService()

    private let baseURL   = LunaConfig.backendURL
    private let appSecret = LunaConfig.appSecret
    private let timeout: TimeInterval = 15

    // MARK: - Authenticated request (JWT Bearer token)

    func request<T: Decodable>(
        path: String,
        method: String = "GET",
        body: [String: Any]? = nil
    ) async throws -> T {

        guard LunaConfig.backendConfigured else {
            throw BackendError.notConfigured
        }

        // Ensure a token exists; register device if not yet done.
        if TokenManager.shared.token == nil {
            await TokenManager.shared.register()
        }

        let result: T = try await performRequest(
            path: path,
            method: method,
            body: body,
            useJWT: true
        )
        return result
    }

    // MARK: - Public request (X-App-Secret only — used for /auth/register)

    func requestPublic<T: Decodable>(
        path: String,
        method: String = "GET",
        body: [String: Any]? = nil
    ) async throws -> T {

        guard LunaConfig.backendConfigured else {
            throw BackendError.notConfigured
        }
        return try await performRequest(path: path, method: method, body: body, useJWT: false)
    }

    // MARK: - Core implementation

    private func performRequest<T: Decodable>(
        path: String,
        method: String,
        body: [String: Any]?,
        useJWT: Bool
    ) async throws -> T {

        guard let url = URL(string: baseURL + path) else {
            throw URLError(.badURL)
        }

        var req = URLRequest(url: url, timeoutInterval: timeout)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if useJWT, let token = TokenManager.shared.token {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        } else {
            req.setValue(appSecret, forHTTPHeaderField: "X-App-Secret")
        }

        if let body {
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(for: req)
        } catch let urlError as URLError where urlError.code == .timedOut {
            throw BackendError.timeout
        }

        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        switch http.statusCode {
        case 200...299: break
        case 401:
            // Token expired — clear it so the next call re-registers
            TokenManager.shared.invalidate()
            throw BackendError.unauthorized
        case 429:
            throw BackendError.rateLimited
        default:
            throw BackendError.serverError(http.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw BackendError.decodingFailed
        }
    }

    // MARK: - Partner Mode

    func createPartnerPair(deviceId: String) async throws -> PartnerPairResponse {
        return try await request(
            path: "/partner/create",
            method: "POST",
            body: ["deviceId": deviceId]
        )
    }

    func joinPartnerPair(inviteCode: String, deviceId: String) async throws -> PartnerJoinResponse {
        return try await request(
            path: "/partner/join",
            method: "POST",
            body: ["inviteCode": inviteCode, "deviceId": deviceId]
        )
    }

    func publishPartnerSnapshot(
        pairId: String,
        snapshot: PartnerSnapshot
    ) async throws {
        let _: StatusResponse = try await request(
            path: "/partner/snapshot",
            method: "POST",
            body: [
                "pairId": pairId,
                "phase": snapshot.phase,
                "phaseEmoji": snapshot.phaseEmoji,
                "energyLevel": snapshot.energyLevel,
                "partnerTip": snapshot.partnerTip,
                "phaseDescription": snapshot.phaseDescription
            ]
        )
    }

    func fetchPartnerSnapshot(pairId: String) async throws -> PartnerSnapshotResponse {
        return try await request(path: "/partner/snapshot/\(pairId)")
    }

    func disconnectPartner(pairId: String, deviceId: String) async throws {
        let _: StatusResponse = try await request(
            path: "/partner/disconnect",
            method: "DELETE",
            body: ["pairId": pairId, "deviceId": deviceId]
        )
    }

    // MARK: - Referral

    func registerReferralCode(code: String, deviceId: String) async throws {
        let _: StatusResponse = try await request(
            path: "/referral/register",
            method: "POST",
            body: ["code": code, "deviceId": deviceId]
        )
    }

    func redeemReferralCode(code: String, deviceId: String) async throws -> ReferralRedeemResponse {
        return try await request(
            path: "/referral/redeem",
            method: "POST",
            body: ["code": code, "deviceId": deviceId]
        )
    }

    func fetchReferralStats(deviceId: String) async throws -> ReferralStatsResponse {
        return try await request(path: "/referral/stats/\(deviceId)")
    }

    // MARK: - Shared Grocery List

    func fetchGroceryList(pairId: String) async throws -> [SharedGroceryItem] {
        let response: GroceryListResponse = try await request(path: "/grocery/\(pairId)")
        return response.items
    }

    func addGroceryItem(pairId: String, name: String, addedBy: String) async throws -> SharedGroceryItem {
        let response: GroceryItemResponse = try await request(
            path: "/grocery/\(pairId)/add",
            method: "POST",
            body: ["name": name, "addedBy": addedBy]
        )
        return response.item
    }

    func checkGroceryItem(pairId: String, itemId: String, isChecked: Bool) async throws {
        let _: StatusResponse = try await request(
            path: "/grocery/\(pairId)/check/\(itemId)",
            method: "PATCH",
            body: ["isChecked": isChecked]
        )
    }

    func deleteGroceryItem(pairId: String, itemId: String) async throws {
        let _: StatusResponse = try await request(
            path: "/grocery/\(pairId)/item/\(itemId)",
            method: "DELETE"
        )
    }

    func clearCheckedItems(pairId: String) async throws {
        let _: StatusResponse = try await request(
            path: "/grocery/\(pairId)/clear-checked",
            method: "DELETE"
        )
    }

    func savePartnerPhone(pairId: String, phone: String) async throws {
        let _: StatusResponse = try await request(
            path: "/grocery/\(pairId)/phone",
            method: "PATCH",
            body: ["phone": phone]
        )
    }

    func fetchPartnerPhone(pairId: String) async throws -> String? {
        let response: PhoneResponse = try await request(path: "/grocery/\(pairId)/phone")
        return response.phone
    }
}

// MARK: - Response models

struct PartnerPairResponse: Decodable {
    let pairId: String
    let inviteCode: String
}

struct PartnerJoinResponse: Decodable {
    let pairId: String
    let status: String
}

struct PartnerSnapshotResponse: Decodable {
    let phase: String
    let phaseEmoji: String
    let energyLevel: String
    let partnerTip: String
    let phaseDescription: String
    let updatedAt: String
}

struct ReferralRedeemResponse: Decodable {
    let status: String
    let rewardDays: Int
    let message: String
}

struct ReferralStatsResponse: Decodable {
    let totalReferrals: Int
    let totalRewardDays: Int
}

struct StatusResponse: Decodable {
    let status: String
}
