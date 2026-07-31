import Foundation
import Combine

/// Manages downloadable, offline-capable translation packs.
/// Bundled JSON files (Resources/i18n/<lang>.json) work fully offline;
/// updated packs are downloaded from the backend and cached on disk.
final class LanguagePackManager: ObservableObject {

    static let shared = LanguagePackManager()

    @Published private(set) var revision = 0
    @Published private(set) var isUpdating = false

    private let lock = NSLock()
    private var master: [String: String] = [:]
    private var activeStrings: [String: String] = [:]
    private var activeLang: String = "en"

    private let cacheDir: URL = {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("i18n", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    private init() {
        let m = loadBundled("en") ?? [:]
        lock.lock(); master = m; lock.unlock()
        reloadActive()
    }

    // MARK: - Lookup (thread-safe, synchronous)

    func string(for key: String) -> String {
        lock.lock(); defer { lock.unlock() }
        if activeLang == "en" { return key }
        return activeStrings[key] ?? master[key] ?? key
    }

    // MARK: - Active pack

    func reloadActive() {
        let lang = LanguageManager.shared.current.rawValue
        let strings: [String: String]
        if lang == "en" {
            strings = [:]
        } else {
            strings = loadFromDisk(lang) ?? loadBundled(lang) ?? [:]
        }
        lock.lock()
        activeLang = lang
        activeStrings = strings
        lock.unlock()
        bumpRevision()
    }

    // MARK: - Refresh / download

    func refreshCurrentLanguage() async {
        let lang = LanguageManager.shared.current
        guard lang != .en, LunaConfig.backendConfigured else { return }
        await download(lang: lang.rawValue, force: false)
        reloadActive()
    }

    func updatePack(_ lang: AppLanguage) async {
        guard lang != .en else { return }
        await download(lang: lang.rawValue, force: true)
        if lang == LanguageManager.shared.current { reloadActive() }
    }

    func hasDownloadedPack(_ lang: AppLanguage) -> Bool {
        FileManager.default.fileExists(atPath: cacheDir.appendingPathComponent("\(lang.rawValue).json").path)
    }

    private func download(lang: String, force: Bool) async {
        if !force, hasDownloadedPack(AppLanguage(rawValue: lang) ?? .en),
           UserDefaults.standard.string(forKey: versionKey(lang)) != nil {
            return
        }
        await MainActor.run { isUpdating = true }
        defer { Task { @MainActor in self.isUpdating = false } }
        do {
            let pack: LanguagePackResponse = try await BackendService.shared.request(path: "/i18n/\(lang)")
            guard pack.version != "master-fallback", !pack.strings.isEmpty else { return }
            try saveToDisk(lang: lang, strings: pack.strings, version: pack.version)
        } catch {
            print("LanguagePackManager: download(\(lang)) failed —", error.localizedDescription)
        }
    }

    // MARK: - IO

    private func versionKey(_ lang: String) -> String { "luna_i18n_version_\(lang)" }

    private func saveToDisk(lang: String, strings: [String: String], version: String) throws {
        let url = cacheDir.appendingPathComponent("\(lang).json")
        let data = try JSONSerialization.data(withJSONObject: strings, options: [])
        try data.write(to: url, options: .atomic)
        UserDefaults.standard.set(version, forKey: versionKey(lang))
    }

    private func loadFromDisk(_ lang: String) -> [String: String]? {
        let url = cacheDir.appendingPathComponent("\(lang).json")
        guard let data = try? Data(contentsOf: url) else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: String]
    }

    private func loadBundled(_ lang: String) -> [String: String]? {
        guard let url = Bundle.main.url(forResource: lang, withExtension: "json", subdirectory: "i18n")
            ?? Bundle.main.url(forResource: lang, withExtension: "json")
        else { return nil }
        guard let data = try? Data(contentsOf: url) else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: String]
    }

    private func bumpRevision() {
        if Thread.isMainThread { revision &+= 1 }
        else { Task { @MainActor in self.revision &+= 1 } }
    }
}

struct LanguagePackResponse: Decodable {
    let lang: String
    let version: String
    let strings: [String: String]
}
