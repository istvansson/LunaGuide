import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {

    case en
    case hu
    case de
    case es
    case fr
    case it
    case pt
    case pl
    case nl
    case ja
    case ko
    case zhHans = "zh-Hans"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .en:     return "English"
        case .hu:     return "Magyar"
        case .de:     return "Deutsch"
        case .es:     return "Español"
        case .fr:     return "Français"
        case .it:     return "Italiano"
        case .pt:     return "Português"
        case .pl:     return "Polski"
        case .nl:     return "Nederlands"
        case .ja:     return "日本語"
        case .ko:     return "한국어"
        case .zhHans: return "中文"
        }
    }

    static func detectFromSystem() -> AppLanguage {
        let code = Locale.current.language.languageCode?.identifier ?? "en"

        // Chinese needs special handling
        if code == "zh" {
            return .zhHans
        }

        return AppLanguage(rawValue: code) ?? .en
    }
}
