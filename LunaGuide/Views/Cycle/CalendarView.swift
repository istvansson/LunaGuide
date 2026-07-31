import SwiftUI
import CoreData

struct CalendarView: View {

    @StateObject var viewModel = CalendarViewModel()
    @ObservedObject private var noteStore = CalendarNoteStore.shared
    @ObservedObject private var langManager = LanguageManager.shared

    @Environment(\.managedObjectContext) private var context

    @State private var showAddCycle = false
    @State private var selectedDate: Date? = nil
    @State private var tappedDate: Date? = nil
    @State private var showDaySheet = false

    var body: some View {

        NavigationView {

            VStack(spacing: 0) {

                monthHeader

                weekdayLabels

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible()), count: 7),
                    spacing: 8
                ) {
                    ForEach(0..<viewModel.leadingEmptyCells, id: \.self) { _ in
                        Color.clear.frame(width: 40, height: 46)
                    }

                    ForEach(viewModel.days, id: \.self) { date in

                        DayCellView(
                            date: date,
                            isPeriod: viewModel.periodDays.contains {
                                Calendar.current.isDate($0, inSameDayAs: date)
                            },
                            isFertile: viewModel.fertileDays.contains {
                                Calendar.current.isDate($0, inSameDayAs: date)
                            },
                            isToday: Calendar.current.isDateInToday(date),
                            isSelected: tappedDate.map {
                                Calendar.current.isDate($0, inSameDayAs: date)
                            } ?? false,
                            hasNote: noteStore.hasNote(for: date)
                        )
                        .onTapGesture {
                            Haptics.selection()
                            tappedDate = date
                            selectedDate = date
                            showDaySheet = true
                        }
                    }
                }
                .padding(.horizontal)

                legend

                Divider().padding(.vertical, 8)

                VStack(spacing: 10) {

                    Button {
                        tappedDate = nil
                        showAddCycle = true
                    } label: {
                        Label(Loc.t("Log period start"), systemImage: "drop.fill")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(LunaTheme.blush)

                    NavigationLink(destination: CycleHistoryView()) {
                        Label(Loc.t("View history"), systemImage: "list.bullet.rectangle")
                            .font(.subheadline)
                    }
                }
                .padding()
            }
            .navigationTitle(Loc.t("Cycle Calendar"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { viewModel.goToPreviousMonth() } label: {
                        Image(systemName: "chevron.left")
                    }
                    Button { viewModel.goToNextMonth() } label: {
                        Image(systemName: "chevron.right")
                    }
                }
            }
            .sheet(isPresented: $showAddCycle, onDismiss: {
                viewModel.loadCycleData()
            }) {
                AddCycleView()
                    .environment(\.managedObjectContext, context)
            }
            .background(LunaTheme.background.ignoresSafeArea())
            .sheet(isPresented: $showDaySheet, onDismiss: {
                tappedDate = nil
            }) {
                if let date = selectedDate {
                    CalendarDaySheet(date: date) {
                        showDaySheet = false
                        logPeriodOn(date: date)
                    }
                }
            }
        }
    }

    // MARK: Month header

    private var monthHeader: some View {

        HStack {
            Button {
                Haptics.light()
                viewModel.goToPreviousMonth()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundColor(LunaTheme.accent)
            }

            Spacer()

            Text(viewModel.monthTitle)
                .font(.headline)

            Spacer()

            Button {
                Haptics.light()
                viewModel.goToNextMonth()
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundColor(LunaTheme.accent)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    // MARK: Weekday labels

    private var localizedWeekdays: [String] {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: langManager.current.rawValue)
        var symbols = cal.veryShortWeekdaySymbols // [Sun, Mon, ..., Sat]
        symbols.append(symbols.removeFirst())      // rotate to Mon-first
        return symbols
    }

    private var weekdayLabels: some View {

        HStack {
            ForEach(localizedWeekdays, id: \.self) { day in
                Text(day)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }

    // MARK: Legend

    private var legend: some View {

        HStack(spacing: 16) {

            HStack(spacing: 5) {
                Circle().fill(LunaTheme.blush.opacity(0.8)).frame(width: 10, height: 10)
                Text(Loc.t("Period")).font(.caption2).foregroundColor(.gray)
            }

            HStack(spacing: 5) {
                Circle().fill(Color.green.opacity(0.7)).frame(width: 10, height: 10)
                Text(Loc.t("Fertile")).font(.caption2).foregroundColor(.gray)
            }

            HStack(spacing: 5) {
                Circle().stroke(LunaTheme.accent, lineWidth: 1.5).frame(width: 10, height: 10)
                Text(Loc.t("Today")).font(.caption2).foregroundColor(.gray)
            }

            HStack(spacing: 5) {
                Circle().fill(LunaTheme.accent).frame(width: 5, height: 5)
                Text(Loc.t("Notes")).font(.caption2).foregroundColor(.gray)
            }
        }
        .padding(.top, 8)
    }

    // MARK: Log period on date (with real cycle-length calculation)

    private func logPeriodOn(date: Date) {

        let ctx = PersistenceController.shared.container.viewContext

        let req: NSFetchRequest<Cycle> = Cycle.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(keyPath: \Cycle.startDate, ascending: false)]
        req.fetchLimit = 1
        let previous = try? ctx.fetch(req).first

        let realLength: Int
        if let prev = previous, let prevStart = prev.startDate {
            let days = Calendar.current.dateComponents([.day], from: prevStart, to: date).day ?? 28
            realLength = max(15, min(days, 60))
        } else {
            realLength = 28
        }

        let newCycle = Cycle(context: ctx)
        newCycle.id = UUID()
        newCycle.startDate = date
        newCycle.length = Int16(realLength)

        do {
            try ctx.save()
            viewModel.loadCycleData()
            CycleNotificationService.scheduleCycleNotifications(
                cycleStart: date,
                cycleLength: realLength
            )
        } catch {
            print("Log period error:", error)
        }
    }
}

// MARK: - Day detail sheet

private struct CalendarDaySheet: View {

    let date: Date
    let onLogPeriod: () -> Void

    @State private var noteText: String = ""
    @FocusState private var noteFocused: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {

        NavigationView {

            VStack(alignment: .leading, spacing: 20) {

                Text(date.formatted(date: .long, time: .omitted))
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                VStack(alignment: .leading, spacing: 6) {

                    Label(Loc.t("Notes"), systemImage: "note.text")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    ZStack(alignment: .topLeading) {

                        if noteText.isEmpty {
                            Text(Loc.t("Add a note for this day..."))
                                .foregroundColor(.secondary.opacity(0.6))
                                .font(.body)
                                .padding(.top, 10)
                                .padding(.leading, 5)
                        }

                        TextEditor(text: $noteText)
                            .frame(minHeight: 120)
                            .scrollContentBackground(.hidden)
                            .opacity(noteText.isEmpty ? 0.85 : 1)
                            .focused($noteFocused)
                    }
                    .padding(10)
                    .background(LunaTheme.warmBeige.opacity(0.4))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                LunaTheme.accent.opacity(noteFocused ? 0.9 : 0.4),
                                lineWidth: noteFocused ? 1.8 : 1.2
                            )
                    )
                    .cornerRadius(12)
                    .animation(.easeInOut(duration: 0.2), value: noteFocused)
                }

                Button {
                    saveNote()
                    onLogPeriod()
                } label: {
                    Label(Loc.t("Log Period Start"), systemImage: "drop.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(LunaTheme.blush)

                Spacer()
            }
            .padding()
            .background(LunaTheme.background.ignoresSafeArea())
            .navigationTitle(Loc.t("Day Details"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(Loc.t("Done")) {
                        saveNote()
                        dismiss()
                    }
                    .bold()
                }
            }
            .onAppear {
                noteText = CalendarNoteStore.shared.note(for: date)
            }
        }
    }

    private func saveNote() {
        CalendarNoteStore.shared.setNote(noteText, for: date)
    }
}
