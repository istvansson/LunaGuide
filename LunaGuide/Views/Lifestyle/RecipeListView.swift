import SwiftUI
import CoreData

struct RecipeListView: View {

    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \Recipe.phase, ascending: true)])
    private var allRecipes: FetchedResults<Recipe>

    @FetchRequest(sortDescriptors: [])
    private var profiles: FetchedResults<UserProfile>

    private var userDiet: DietType {
        profiles.first.flatMap { DietType(rawValue: $0.dietType ?? "") } ?? .omnivore
    }

    // Vegetarian can eat vegan recipes too; vegan only eats vegan.
    private var filteredRecipes: [Recipe] {
        allRecipes.filter { recipe in
            let dt = recipe.dietType ?? "omnivore"
            switch userDiet {
            case .omnivore:   return true
            case .vegetarian: return dt == "vegetarian" || dt == "vegan"
            case .vegan:      return dt == "vegan"
            }
        }
    }

    var body: some View {

        ScrollView {

            if filteredRecipes.isEmpty {
                emptyState
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(filteredRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            recipeRow(recipe)
                        }
                    }
                }
                .padding()
            }
        }
        .background(LunaTheme.background.ignoresSafeArea())
        .navigationTitle(Loc.t("Recipes"))
        .lunaNavigationBar()
    }

    private func recipeRow(_ recipe: Recipe) -> some View {

        HStack(spacing: 14) {

            Image(systemName: dietIcon(for: recipe.dietType))
                .font(.title2)
                .foregroundColor(dietColor(for: recipe.dietType))
                .frame(width: 44, height: 44)
                .background(dietColor(for: recipe.dietType).opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name ?? "")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.primary)

                HStack(spacing: 6) {
                    if let phase = recipe.phase, !phase.isEmpty {
                        Text(Loc.t(phase))
                            .font(.caption)
                            .foregroundColor(LunaTheme.accent)
                    }
                    if let dt = recipe.dietType, dt != "omnivore" {
                        Text("·")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(Loc.t(dt.capitalized))
                            .font(.caption)
                            .foregroundColor(dietColor(for: dt))
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding()
        .background(LunaTheme.card)
        .cornerRadius(14)
        .shadow(color: Color(hex: 0xC4A882).opacity(0.12), radius: 5, x: 0, y: 2)
    }

    private func dietIcon(for dietType: String?) -> String {
        switch dietType {
        case "vegan":       return "carrot"
        case "vegetarian":  return "leaf"
        default:            return "fork.knife"
        }
    }

    private func dietColor(for dietType: String?) -> Color {
        switch dietType {
        case "vegan":       return LunaTheme.sage
        case "vegetarian":  return LunaTheme.mint
        default:            return LunaTheme.peach
        }
    }

    private var emptyState: some View {

        VStack(spacing: 16) {

            Image(systemName: "fork.knife")
                .font(.system(size: 48))
                .foregroundColor(LunaTheme.accent.opacity(0.4))
                .padding(.top, 60)

            Text(Loc.t("No recipes yet"))
                .font(.title3)
                .bold()

            Text(Loc.t("Recipes will be suggested based on your cycle phase."))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}
