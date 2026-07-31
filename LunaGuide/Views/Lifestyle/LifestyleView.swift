import SwiftUI
import CoreData

struct LifestyleView: View {

    @FetchRequest(sortDescriptors: [])
    private var users: FetchedResults<UserProfile>

    @StateObject private var cycleVM = CycleViewModel()

    var body: some View {

        NavigationView {

            ScrollView {

                VStack(spacing: 16) {

                    phaseHeader
                    foodsCard
                    workoutCard
                    recipesCard
                }
                .padding()
            }
            .background(LunaTheme.background.ignoresSafeArea())
            .navigationTitle(Loc.t("Lifestyle"))
            .lunaNavigationBar()
        }
    }

    // MARK: Computed helpers

    private var diet: DietType {
        DietType(rawValue: users.first?.dietType ?? "omnivore") ?? .omnivore
    }

    private var foods: [String] {
        NutritionService.recommendedFoods(phase: cycleVM.currentPhase, diet: diet)
    }

    // MARK: Phase header

    private var phaseHeader: some View {
        HStack(spacing: 14) {
            Text(phaseEmoji)
                .font(.system(size: 40))

            VStack(alignment: .leading, spacing: 4) {
                Text(Loc.t(cycleVM.currentPhase) + " " + Loc.t("Phase"))
                    .font(.title3.bold())
                    .foregroundColor(.white)
                Text("\(Loc.t("Day")) \(cycleVM.currentDay) \(Loc.t("of your cycle"))")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
            }

            Spacer()
        }
        .padding()
        .background(
            LinearGradient(
                colors: LunaTheme.phaseGradient(cycleVM.currentPhase),
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: LunaTheme.phaseColor(cycleVM.currentPhase).opacity(0.25),
                radius: 10, x: 0, y: 4)
    }

    private var phaseEmoji: String {
        switch cycleVM.currentPhase {
        case "Menstrual":  return "🌑"
        case "Follicular": return "🌱"
        case "Ovulation":  return "🌕"
        case "Luteal":     return "🍂"
        default:           return "🌙"
        }
    }

    // MARK: Foods card

    private var foodsCard: some View {

        VStack(alignment: .leading, spacing: 12) {

            Label(Loc.t("Recommended Foods"), systemImage: "leaf.fill")
                .font(.headline)
                .foregroundColor(LunaTheme.accent)

            if foods.isEmpty {
                Text(Loc.t("No recommendations available"))
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 8
                ) {
                    ForEach(foods.prefix(6), id: \.self) { food in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(LunaTheme.accent.opacity(0.4))
                                .frame(width: 6, height: 6)
                            Text(food)
                                .font(.caption)
                            Spacer()
                        }
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.card)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    // MARK: Workout card

    private var workoutCard: some View {

        HStack(spacing: 14) {

            Image(systemName: workoutIcon)
                .font(.title2)
                .foregroundColor(LunaTheme.accent)
                .frame(width: 44, height: 44)
                .background(LunaTheme.accent.opacity(0.1))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(Loc.t("Workout Suggestion"))
                    .font(.subheadline)
                    .bold()
                Text(workoutName)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(workoutDuration)
                    .font(.caption2)
                    .foregroundColor(LunaTheme.accent)
            }

            Spacer()
        }
        .padding()
        .background(LunaTheme.card)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    private var workoutIcon: String {
        switch cycleVM.currentPhase {
        case "Menstrual":  return "figure.mind.and.body"
        case "Follicular": return "figure.run"
        case "Ovulation":  return "figure.strengthtraining.traditional"
        case "Luteal":     return "figure.yoga"
        default:           return "figure.walk"
        }
    }

    private var workoutName: String {
        switch cycleVM.currentPhase {
        case "Menstrual":  return Loc.t("Restorative yoga")
        case "Follicular": return Loc.t("Cardio / running")
        case "Ovulation":  return Loc.t("Strength training")
        case "Luteal":     return Loc.t("Gentle yoga")
        default:           return Loc.t("Light walk")
        }
    }

    private var workoutDuration: String {
        switch cycleVM.currentPhase {
        case "Menstrual":  return Loc.t("20–30 min · low intensity")
        case "Follicular": return Loc.t("30–45 min · high intensity")
        case "Ovulation":  return Loc.t("30–60 min · peak intensity")
        case "Luteal":     return Loc.t("20–30 min · low intensity")
        default:           return Loc.t("20 min · easy")
        }
    }

    // MARK: Recipes card

    private var recipesCard: some View {

        NavigationLink(destination: RecipeListView()) {
            HStack(spacing: 14) {

                Image(systemName: "fork.knife")
                    .font(.title2)
                    .foregroundColor(LunaTheme.accent)
                    .frame(width: 44, height: 44)
                    .background(LunaTheme.accent.opacity(0.1))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(Loc.t("Browse Recipes"))
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.primary)
                    Text(Loc.t("Phase-matched meals for you"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .padding()
            .background(LunaTheme.card)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(PressableButtonStyle())
    }
}
