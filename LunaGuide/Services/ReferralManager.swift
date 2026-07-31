import Foundation

class ReferralManager {

    private static let key = "luna_referral_code"

    /// Returns the user's persistent referral code, generating one on first launch.
    static var persistedCode: String {
        if let saved = UserDefaults.standard.string(forKey: key) {
            return saved
        }
        let new = String(UUID().uuidString.prefix(6).uppercased())
        UserDefaults.standard.set(new, forKey: key)
        return new
    }

    static func generateCode() -> String {
        persistedCode
    }
}
