import Foundation

/// Manages the device-scoped JWT used for backend authentication.
///
/// Flow:
///   1. On first launch → `registerIfNeeded()` → POST /auth/register → store JWT in Keychain
///   2. Every request in BackendService reads `TokenManager.shared.token`
///   3. On 401 response → `invalidate()` → next request triggers re-registration
class TokenManager {

    static let shared = TokenManager()

    private let tokenKey    = "luna_jwt_token"
    private let deviceIdKey = "luna_device_id"

    // Stable device identifier — generated once, never changes.
    var deviceId: String {
        if let existing = UserDefaults.standard.string(forKey: deviceIdKey) {
            return existing
        }
        let new = UUID().uuidString
        UserDefaults.standard.set(new, forKey: deviceIdKey)
        return new
    }

    var token: String? {
        KeychainService.load(for: tokenKey)
    }

    // MARK: - Registration

    /// Calls /auth/register if no token is stored yet.
    /// Safe to call on every launch — no-op when token already exists.
    func registerIfNeeded() async {
        guard token == nil else { return }
        await register()
    }

    func register() async {
        do {
            let response: DeviceTokenResponse = try await BackendService.shared.requestPublic(
                path: "/auth/register",
                method: "POST",
                body: ["deviceId": deviceId]
            )
            KeychainService.save(response.token, for: tokenKey)
        } catch {
            print("TokenManager: registration failed —", error.localizedDescription)
        }
    }

    // MARK: - Invalidation (called on 401)

    func invalidate() {
        KeychainService.delete(for: tokenKey)
    }

    // MARK: - Logout / data deletion

    func clearAll() {
        KeychainService.delete(for: tokenKey)
        UserDefaults.standard.removeObject(forKey: deviceIdKey)
    }
}

// MARK: - Response model

struct DeviceTokenResponse: Decodable {
    let token: String
}
