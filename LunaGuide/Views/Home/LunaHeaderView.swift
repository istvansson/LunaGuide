import SwiftUI

struct LunaHeaderView: View {

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return Loc.t("Good morning")
        case 12..<18: return Loc.t("Good afternoon")
        default:     return Loc.t("Good evening")
        }
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        f.locale = Locale(identifier: LanguageManager.shared.current.rawValue)
        return f.string(from: Date())
    }

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.title2.bold())
                    .foregroundColor(LunaTheme.textPrimary)
                Text(dateString)
                    .font(.subheadline)
                    .foregroundColor(LunaTheme.textSecondary)
            }

            Spacer()

            ZStack {
                Circle()
                    .fill(LunaTheme.mint.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 18))
                    .foregroundColor(LunaTheme.mint)
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
    }
}
