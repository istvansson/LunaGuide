import SwiftUI

struct WatchWorkoutView: View {

    @EnvironmentObject var store: WatchStore

    var body: some View {

        ScrollView {

            VStack(spacing: 8) {

                Text("Today")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Image(systemName: workoutIcon)
                    .font(.system(size: 28))
                    .foregroundColor(workoutColor)

                Text(workoutName)
                    .font(.title3)
                    .bold()
                    .multilineTextAlignment(.center)

                Text(workoutDuration)
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Text(workoutReason)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 4)
                    .padding(.top, 4)
            }
            .padding(.vertical, 4)
        }
    }

    private var workoutIcon: String {
        switch store.context.phase {
        case "Menstrual":  return "figure.mind.and.body"
        case "Follicular": return "figure.run"
        case "Ovulation":  return "figure.strengthtraining.traditional"
        case "Luteal":     return "figure.yoga"
        default:           return "figure.walk"
        }
    }

    private var workoutColor: Color {
        switch store.context.phase {
        case "Menstrual":  return .red
        case "Follicular": return .green
        case "Ovulation":  return .yellow
        case "Luteal":     return Color(red: 0.36, green: 0.48, blue: 0.31) // sage green
        default:           return .gray
        }
    }

    private var workoutName: String {
        switch store.context.phase {
        case "Menstrual":  return "Restorative yoga"
        case "Follicular": return "Cardio / running"
        case "Ovulation":  return "Strength training"
        case "Luteal":     return "Gentle yoga"
        default:           return "Light walk"
        }
    }

    private var workoutDuration: String {
        switch store.context.phase {
        case "Menstrual":  return "20–30 min · low"
        case "Follicular": return "30–45 min · high"
        case "Ovulation":  return "30–60 min · peak"
        case "Luteal":     return "20–30 min · low"
        default:           return "20 min · easy"
        }
    }

    private var workoutReason: String {
        switch store.context.phase {
        case "Menstrual":
            return "Energy is low — gentle is enough."
        case "Follicular":
            return "Estrogen rising — you can push hard."
        case "Ovulation":
            return "Peak strength window."
        case "Luteal":
            return "Body is preparing — be kind to it."
        default:
            return "Listen to your body."
        }
    }
}
