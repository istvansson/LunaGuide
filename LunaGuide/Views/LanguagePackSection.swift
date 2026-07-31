import SwiftUI

struct LanguagePackSection: View {

    @StateObject private var packs = LanguagePackManager.shared
    @ObservedObject private var langManager = LanguageManager.shared

    var body: some View {
        Section {
            Picker(Loc.t("Language"), selection: Binding(
                get: { langManager.current },
                set: { langManager.setLanguage($0) }
            )) {
                ForEach(AppLanguage.allCases) { lang in
                    Text(lang.displayName).tag(lang)
                }
            }

            if langManager.current != .en {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(langManager.current.displayName)
                            .font(.subheadline)
                        Text(packs.hasDownloadedPack(langManager.current)
                             ? Loc.t("Updated")
                             : Loc.t("Bundled"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    if packs.isUpdating {
                        ProgressView()
                    } else {
                        Button(Loc.t("Update")) {
                            Task { await packs.updatePack(langManager.current) }
                        }
                        .font(.subheadline)
                        .foregroundColor(LunaTheme.accent)
                    }
                }
            }
        } header: {
            Text(Loc.t("Language"))
        } footer: {
            Text(Loc.t("All languages work offline. Updates download the latest translations when you're online."))
                .font(.caption)
        }
        .id(packs.revision)
    }
}
