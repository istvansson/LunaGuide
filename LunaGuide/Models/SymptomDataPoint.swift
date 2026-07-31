import Foundation

struct SymptomDataPoint: Identifiable {

    let id = UUID()

    let date: Date

    let mood: Int
    let energy: Int
    let cramps: Int
}
