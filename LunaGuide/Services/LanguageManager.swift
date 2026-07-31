import Foundation
import SwiftUI
import Combine

class LanguageManager: ObservableObject {

    static let shared = LanguageManager()

    private static let storageKey = "app_language"

    @Published var current: AppLanguage

    private init() {
        if let raw = UserDefaults.standard.string(forKey: Self.storageKey),
           let saved = AppLanguage(rawValue: raw) {
            current = saved
        } else {
            current = AppLanguage.detectFromSystem()
        }
    }

    func setLanguage(_ lang: AppLanguage) {
        guard lang != current else { return }
        current = lang
        UserDefaults.standard.set(lang.rawValue, forKey: Self.storageKey)
        UserDefaults.standard.set([lang.rawValue], forKey: "AppleLanguages")

        LanguagePackManager.shared.reloadActive()
        Task { await LanguagePackManager.shared.refreshCurrentLanguage() }
    }
}
