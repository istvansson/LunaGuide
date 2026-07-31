import SwiftUI

struct RecipeDetailView: View {

    var recipe: Recipe

    @StateObject private var languagePacks = LanguagePackManager.shared
    @State private var display: TranslatedRecipe?
    @State private var isTranslating = false

    private var currentLang: AppLanguage { LanguageManager.shared.current }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                VStack(alignment: .leading, spacing: 6) {
                    Text(display?.title ?? recipe.name ?? "")
                        .font(.title2)
                        .bold()

                    if let phase = recipe.phase, !phase.isEmpty {
                        Label(Loc.t(phase), systemImage: "moon.circle.fill")
                            .font(.caption)
                            .foregroundColor(LunaTheme.accent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(LunaTheme.accent.opacity(0.1))
                            .cornerRadius(20)
                    }
                }

                if isTranslating {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text(Loc.t("Loading..."))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                let ingredients = display?.ingredients ?? recipe.ingredients ?? ""
                if !ingredients.isEmpty {
                    sectionCard(title: Loc.t("Ingredients"), icon: "list.bullet") {
                        Text(ingredients).font(.subheadline)
                    }
                }

                let instructions = display?.instructions ?? recipe.instructions ?? ""
                if !instructions.isEmpty {
                    sectionCard(title: Loc.t("Instructions"), icon: "text.book.closed.fill") {
                        Text(instructions).font(.subheadline)
                    }
                }
            }
            .padding()
        }
        .background(LunaTheme.background.ignoresSafeArea())
        .navigationTitle(Loc.t("Recipe"))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: currentLang) {
            await loadTranslation()
        }
    }

    private func loadTranslation() async {
        guard currentLang != .en else { display = nil; return }

        let id = recipe.id?.uuidString ?? recipe.name ?? UUID().uuidString

        if let cached = RecipeTranslationService.shared.cachedOnly(id: id) {
            display = cached
            return
        }

        isTranslating = true
        display = await RecipeTranslationService.shared.translated(
            id: id,
            title: recipe.name ?? "",
            ingredients: recipe.ingredients ?? "",
            instructions: recipe.instructions ?? ""
        )
        isTranslating = false
    }

    private func sectionCard<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundColor(LunaTheme.accent)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.card)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
