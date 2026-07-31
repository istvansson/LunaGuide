import SwiftUI
import CoreData

struct AddCycleView: View {

    @Environment(\.dismiss) var dismiss
    @Environment(\.managedObjectContext) private var context

    @State private var startDate = Date()
    @State private var isSaving = false
    @State private var showConfirmation = false

    var existingCycleId: UUID? = nil

    var body: some View {

        NavigationView {

            Form {

                Section {
                    DatePicker(
                        Loc.t("Period start date"),
                        selection: $startDate,
                        in: earliestAllowedDate...Date(),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .tint(LunaTheme.accent)
                } header: {
                    Text(Loc.t("When did your period start?"))
                } footer: {
                    Text(Loc.t("You can log today's start or correct a past date up to 14 days back."))
                        .font(.caption)
                }

                Section(header: Text(Loc.t("This will set"))) {

                    let daysSince = Calendar.current.dateComponents(
                        [.day], from: startDate, to: Date()
                    ).day ?? 0

                    let cycleDay = daysSince + 1
                    let phase = CycleCalculator.calculatePhase(
                        cycleDay: cycleDay,
                        cycleLength: 28
                    )

                    LabeledContent(Loc.t("Cycle day today"), value: "\(cycleDay)")
                    LabeledContent(Loc.t("Current phase"), value: Loc.t(phase))
                    LabeledContent(Loc.t("Start date"), value: startDate.formatted(date: .long, time: .omitted))
                }

                Section {
                    Button {
                        Haptics.medium()
                        saveCycle()
                    } label: {
                        if isSaving {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text(existingCycleId != nil
                                 ? Loc.t("Update cycle start")
                                 : Loc.t("Save"))
                                .frame(maxWidth: .infinity)
                                .bold()
                        }
                    }
                    .disabled(isSaving)
                    .tint(LunaTheme.accent)
                }
            }
            .navigationTitle(existingCycleId != nil
                             ? Loc.t("Correct Cycle Start")
                             : Loc.t("Log Period Start"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Loc.t("Cancel")) { dismiss() }
                }
            }
        }
    }

    // MARK: Helpers

    private var earliestAllowedDate: Date {
        Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date()
    }

    // MARK: Save

    private func saveCycle() {

        isSaving = true

        if let id = existingCycleId {
            updateExistingCycle(id: id)
        } else {
            createNewCycle()
        }
    }

    private func createNewCycle() {

        let request: NSFetchRequest<Cycle> = Cycle.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Cycle.startDate, ascending: false)
        ]
        request.fetchLimit = 1

        let previousCycle = try? context.fetch(request).first
        let realLength = computeRealLength(from: previousCycle)

        let newCycle = Cycle(context: context)
        newCycle.id = UUID()
        newCycle.startDate = startDate
        newCycle.length = Int16(realLength)

        updateUserProfileCycleLength(realLength)

        save()

        CycleNotificationService.scheduleCycleNotifications(
            cycleStart: startDate,
            cycleLength: realLength
        )
    }

    private func updateExistingCycle(id: UUID) {

        let request: NSFetchRequest<Cycle> = Cycle.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)

        if let cycle = try? context.fetch(request).first {
            cycle.startDate = startDate
            save()
        }
    }

    private func computeRealLength(from previousCycle: Cycle?) -> Int {

        guard let prev = previousCycle,
              let prevStart = prev.startDate else {
            let profileRequest: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
            let profile = try? context.fetch(profileRequest).first
            return Int(profile?.cycleLength ?? 28)
        }

        let days = Calendar.current.dateComponents(
            [.day], from: prevStart, to: startDate
        ).day ?? 28

        let clamped = max(15, min(days, 60))
        return clamped
    }

    private func updateUserProfileCycleLength(_ length: Int) {

        let request: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
        if let profile = try? context.fetch(request).first {
            let old = Int(profile.cycleLength)
            let smoothed = Int((Double(old) * 0.6 + Double(length) * 0.4).rounded())
            profile.cycleLength = Int16(smoothed)
        }
    }

    private func save() {
        do {
            try context.save()
            isSaving = false
            dismiss()
        } catch {
            print("Save error:", error)
            isSaving = false
        }
    }
}
