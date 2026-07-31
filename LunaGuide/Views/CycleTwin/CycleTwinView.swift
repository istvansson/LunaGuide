import SwiftUI

struct CycleTwinView: View {

    var currentPhase: String
    // cycleLength is no longer a parameter — the viewModel reads it from CoreData

    @StateObject private var viewModel = CycleTwinViewModel()

    var body: some View {

        NavigationView {

            ScrollView {

                VStack(spacing: 20) {

                    communityHeader

                    if let match = viewModel.match {
                        matchCard(match: match)
                        experiencesCard(match: match)
                        tipCard(match: match)
                    }

                    // Community "what helped" section
                    // Uses viewModel.cycleLength — the real value from CoreData
                    CommunityInsightsSection(
                        phase: currentPhase,
                        cycleLength: viewModel.cycleLength
                    )
                    .padding(.top, 4)

                    privacyNote
                }
                .padding()
            }
            .navigationTitle("Cycle Twin 👥")
            .onAppear {
                viewModel.loadMatch(currentPhase: currentPhase)
            }
        }
    }

    // MARK: Subviews

    private var communityHeader: some View {

        VStack(spacing: 6) {

            Text("\(viewModel.communityCount.formatted()) people")
                .font(.title)
                .bold()
                .foregroundColor(LunaTheme.accent)

            Text("are in the **\(currentPhase)** phase with you right now")
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(LunaTheme.accent.opacity(0.08))
        .cornerRadius(16)
    }

    private func matchCard(match: CycleTwinProfile) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.title)
                    .foregroundColor(LunaTheme.accent)

                VStack(alignment: .leading) {
                    Text("Your Cycle Twin")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(match.anonymousLabel)
                        .font(.headline)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("Cycle")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("\(match.cycleLength) days")
                        .font(.headline)
                }
            }

            Divider()

            HStack(spacing: 16) {
                Label(match.currentPhase, systemImage: "moon.circle")
                    .font(.caption)
                Label(match.dominantSymptom.capitalized, systemImage: "waveform.path.ecg")
                    .font(.caption)
            }
            .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .cornerRadius(16)
    }

    private func experiencesCard(match: CycleTwinProfile) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("What people like you experience")
                .font(.headline)

            VStack(alignment: .leading, spacing: 10) {

                ForEach(match.commonExperiences, id: \.self) { experience in

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(LunaTheme.accent)
                            .font(.caption)
                            .padding(.top, 2)
                        Text(experience)
                            .font(.subheadline)
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LunaTheme.accent.opacity(0.06))
        .cornerRadius(16)
    }

    private func tipCard(match: CycleTwinProfile) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Label("Tip from the community", systemImage: "lightbulb.fill")
                .font(.headline)
                .foregroundColor(.orange)

            Text(match.todayTip)
                .font(.subheadline)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.08))
        .cornerRadius(16)
    }

    private var privacyNote: some View {

        HStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .font(.caption)
                .foregroundColor(.gray)
            Text("All profiles and community data are anonymous. Your personal data never leaves your device.")
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .padding(.horizontal)
        .padding(.bottom)
    }
}
