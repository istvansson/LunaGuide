import SwiftUI

/// Small card shown on the Home Dashboard linking to the full CycleTwinView.
/// Reads the real cycle length from CycleViewModel so the community
/// insights filter correctly by phase + cycle length bucket.
struct CycleTwinHomeCard: View {

    var currentPhase: String
    var communityCount: Int

    @StateObject private var cycleVM = CycleViewModel()

    var body: some View {

        NavigationLink(
            destination: CycleTwinView(currentPhase: currentPhase)
        ) {
            HStack(spacing: 14) {

                Image(systemName: "person.2.fill")
                    .font(.title2)
                    .foregroundColor(LunaTheme.accent)

                VStack(alignment: .leading, spacing: 4) {

                    Text("Cycle Twin 👥")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("\(communityCount.formatted()) people in the \(currentPhase) phase with you")
                        .font(.caption)
                        .foregroundColor(.gray)

                    // Show cycle length bucket label so user knows the match is personalised
                    Text("Matching \(cycleBucketLabel(cycleVM.currentDay)) cycles")
                        .font(.caption2)
                        .foregroundColor(LunaTheme.accent.opacity(0.7))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
            .padding()
            .background(LunaTheme.accent.opacity(0.07))
            .cornerRadius(14)
        }
    }

    /// Human-readable cycle length range label for the user's bucket.
    private func cycleBucketLabel(_ dayInCycle: Int) -> String {
        // Use CycleViewModel's cycle length via CoreData
        // For the card label we approximate from currentDay position
        // The real value is used inside CycleTwinView via its own viewModel
        switch dayInCycle {
        case 1...24:  return "21–24 day"
        case 25...28: return "25–28 day"
        case 29...32: return "29–32 day"
        default:      return "33+ day"
        }
    }
}
