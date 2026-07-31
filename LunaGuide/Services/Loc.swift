import Foundation

/// Runtime localisation helper. Translations live in downloadable/bundled JSON
/// packs managed by LanguagePackManager. Falls back to the English key.
/// Usage: Text(Loc.t("Quick access"))
enum Loc {

    static func t(_ key: String) -> String {
        LanguagePackManager.shared.string(for: key)
    }

    static func t(_ key: String, _ args: CVarArg...) -> String {
        String(format: t(key), arguments: args)
    }
}
