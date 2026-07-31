import Foundation
import Combine

@MainActor
class CommunityInsightsViewModel: ObservableObject {

    // MARK: Insights state
    @Published var insights: CommunityInsights?
    @Published var isLoadingInsights = false

    // MARK: Submission state
    @Published var selectedCategories: Set<ContributionCategory> = []
    @Published var noteText = ""
    @Published var isSubmitting = false
    @Published var hasSubmitted = CommunityService.hasSubmittedToday
    @Published var submissionError: String?
    @Published var showSubmitSheet = false

    // MARK: Load

    func loadInsights(phase: String, cycleLength: Int) {
        isLoadingInsights = true

        Task {
            do {
                insights = try await CommunityService.fetchInsights(
                    phase: phase,
                    cycleLength: cycleLength
                )
            } catch {
                // Silently fail — community data is supplementary
                print("Community insights load error:", error)
            }
            isLoadingInsights = false
        }
    }

    // MARK: Submit

    func submitContribution(phase: String, cycleLength: Int) {
        guard !selectedCategories.isEmpty else { return }

        isSubmitting = true
        submissionError = nil

        Task {
            do {
                let note = noteText.trimmingCharacters(in: .whitespacesAndNewlines)

                try await CommunityService.submit(
                    phase: phase,
                    cycleLength: cycleLength,
                    categories: Array(selectedCategories),
                    note: note.isEmpty ? nil : note
                )

                CommunityService.markSubmittedToday()
                hasSubmitted = true
                showSubmitSheet = false

                // Reload to show updated stats immediately
                await Task.yield()
                loadInsights(phase: phase, cycleLength: cycleLength)

            } catch {
                submissionError = "Could not submit. Try again later."
            }

            isSubmitting = false
        }
    }

    // MARK: Helpers

    func toggleCategory(_ category: ContributionCategory) {
        if selectedCategories.contains(category) {
            selectedCategories.remove(category)
        } else {
            // Max 3 categories
            if selectedCategories.count < 3 {
                selectedCategories.insert(category)
            }
        }
    }
}
