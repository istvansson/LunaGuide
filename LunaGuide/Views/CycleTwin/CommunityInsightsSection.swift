import SwiftUI

/// The "What helped others" section shown inside CycleTwinView.
struct CommunityInsightsSection: View {

    var phase: String
    var cycleLength: Int

    @StateObject private var viewModel = CommunityInsightsViewModel()

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            sectionHeader

            if viewModel.isLoadingInsights {

                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()

            } else if let insights = viewModel.insights,
                      insights.totalContributors > 0 {

                aggregatedStats(insights: insights)

                if !insights.highlights.isEmpty {
                    highlightedComments(highlights: insights.highlights)
                }

                submitButton

            } else {

                emptyState
            }
        }
        .onAppear {
            viewModel.loadInsights(phase: phase, cycleLength: cycleLength)
        }
        .sheet(isPresented: $viewModel.showSubmitSheet) {
            SubmitContributionSheet(
                phase: phase,
                cycleLength: cycleLength,
                viewModel: viewModel
            )
        }
    }

    // MARK: Section header

    private var sectionHeader: some View {

        HStack {

            Text("What helped others 💬")
                .font(.headline)

            Spacer()

            if let insights = viewModel.insights {
                Text("\(insights.totalContributors) people shared")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }

    // MARK: Aggregated category stats

    private func aggregatedStats(insights: CommunityInsights) -> some View {

        VStack(spacing: 10) {

            ForEach(insights.topCategories()) { stat in

                HStack(spacing: 12) {

                    // Category icon
                    if let cat = ContributionCategory(rawValue: stat.category) {
                        Image(systemName: cat.icon)
                            .foregroundColor(LunaTheme.accent)
                            .frame(width: 24)
                    }

                    // Name + bar
                    VStack(alignment: .leading, spacing: 4) {

                        HStack {
                            Text(stat.displayName)
                                .font(.subheadline)
                            Spacer()
                            Text("\(stat.percentage)%")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.gray.opacity(0.15))
                                    .frame(height: 6)

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(LunaTheme.accent.opacity(0.6))
                                    .frame(
                                        width: geo.size.width * CGFloat(stat.percentage) / 100,
                                        height: 6
                                    )
                                    .animation(.easeOut(duration: 0.6), value: stat.percentage)
                            }
                        }
                        .frame(height: 6)
                    }
                }
            }
        }
        .padding()
        .background(LunaTheme.accent.opacity(0.05))
        .cornerRadius(14)
    }

    // MARK: Highlighted comments

    private func highlightedComments(highlights: [CommunityHighlight]) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("From the community")
                .font(.caption)
                .foregroundColor(.gray)

            ForEach(highlights) { highlight in

                HStack(alignment: .top, spacing: 10) {

                    Image(systemName: "quote.opening")
                        .font(.caption)
                        .foregroundColor(LunaTheme.accent)
                        .padding(.top, 2)

                    Text(highlight.note)
                        .font(.subheadline)
                        .foregroundColor(.primary)

                    Spacer()
                }
                .padding(12)
                .background(Color.gray.opacity(0.06))
                .cornerRadius(10)
            }
        }
    }

    // MARK: Submit button

    private var submitButton: some View {

        Group {
            if viewModel.hasSubmitted {

                Label("You shared today — thank you 💜", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity)

            } else {

                Button {
                    Haptics.light()
                    viewModel.showSubmitSheet = true
                } label: {
                    Label("Share what helped you", systemImage: "plus.circle")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    // MARK: Empty state

    private var emptyState: some View {

        VStack(spacing: 10) {

            Text("No community data yet for this phase.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            Text("Be the first to share what helps 💜")
                .font(.caption)
                .foregroundColor(.gray)

            if !viewModel.hasSubmitted {
                Button {
                    viewModel.showSubmitSheet = true
                } label: {
                    Text("Share what helped you")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .tint(LunaTheme.accent)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(14)
    }
}
