import SwiftUI
import CoreData

struct DietSelectionView: View {

    @FetchRequest(sortDescriptors: [])
    private var users: FetchedResults<UserProfile>

    @State private var selectedDiet: DietType = .omnivore

    private var user: UserProfile? { users.first }

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text(Loc.t("Diet Preference"))
                .font(.headline)

            HStack(spacing: 8) {
                ForEach(DietType.allCases) { diet in
                    dietButton(diet)
                }
            }
        }
        .padding()
        .onAppear {
            selectedDiet = DietType(rawValue: user?.dietType ?? "omnivore") ?? .omnivore
        }
    }

    private func dietButton(_ diet: DietType) -> some View {
        let isSelected = selectedDiet == diet
        return Button {
            selectedDiet = diet
            user?.dietType = diet.rawValue
            save()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: diet.icon)
                    .font(.title3)
                Text(diet.displayName)
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? LunaTheme.accent : LunaTheme.warmBeige.opacity(0.6))
            .foregroundColor(isSelected ? .white : LunaTheme.textPrimary)
            .cornerRadius(12)
        }
    }

    private func save() {
        do {
            try user?.managedObjectContext?.save()
        } catch {
            print("Diet save error:", error)
        }
    }
}
