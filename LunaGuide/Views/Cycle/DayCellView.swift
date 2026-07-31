import SwiftUI

struct DayCellView: View {

    var date: Date
    var isPeriod: Bool
    var isFertile: Bool
    var isToday: Bool = false
    var isSelected: Bool = false
    var hasNote: Bool = false

    var body: some View {

        let day = Calendar.current.component(.day, from: date)

        ZStack(alignment: .bottom) {

            ZStack {
                Circle()
                    .fill(backgroundColor)
                    .frame(width: 36, height: 36)

                if isToday && !isPeriod {
                    Circle()
                        .stroke(LunaTheme.accent, lineWidth: 1.5)
                        .frame(width: 36, height: 36)
                }

                Text("\(day)")
                    .font(.system(size: 14, weight: isToday ? .bold : .regular))
                    .foregroundColor(textColor)
            }

            if hasNote {
                Circle()
                    .fill(LunaTheme.accent)
                    .frame(width: 4, height: 4)
                    .offset(y: 3)
            }
        }
        .frame(width: 40, height: 46)
        .scaleEffect(isSelected ? 1.15 : 1.0)
        .animation(.spring(response: 0.2), value: isSelected)
    }

    private var backgroundColor: Color {
        if isSelected  { return LunaTheme.accent.opacity(0.3) }
        if isPeriod    { return LunaTheme.blush.opacity(0.8) }
        if isFertile   { return Color.green.opacity(0.5) }
        if isToday     { return LunaTheme.accent.opacity(0.12) }
        return Color.gray.opacity(0.1)
    }

    private var textColor: Color {
        if isPeriod { return .white }
        if isToday  { return LunaTheme.accent }
        return .primary
    }
}
