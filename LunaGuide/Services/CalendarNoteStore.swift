import Foundation
import Combine

/// Persists per-day free-text notes in UserDefaults keyed by ISO date string.
/// Conforms to ObservableObject so views can react to note changes.
final class CalendarNoteStore: ObservableObject {

    static let shared = CalendarNoteStore()
    private let storageKey = "luna_calendar_notes"

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    private init() {}

    func note(for date: Date) -> String {
        notes[dateKey(date)] ?? ""
    }

    func setNote(_ text: String, for date: Date) {
        var current = notes
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            current.removeValue(forKey: dateKey(date))
        } else {
            current[dateKey(date)] = text
        }
        notes = current
        objectWillChange.send()
    }

    func hasNote(for date: Date) -> Bool {
        !(notes[dateKey(date)] ?? "").isEmpty
    }

    private var notes: [String: String] {
        get { UserDefaults.standard.dictionary(forKey: storageKey) as? [String: String] ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: storageKey) }
    }

    private func dateKey(_ date: Date) -> String {
        Self.dateFormatter.string(from: date)
    }
}
