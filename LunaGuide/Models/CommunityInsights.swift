import Foundation

struct CommunityInsights: Decodable {

    let totalContributors: Int
    let categoryStats: [CategoryStat]
    let highlights: [CommunityHighlight]
    let phase: String
    let cycleBucket: Int

    /// Returns the top N categories by percentage.
    func topCategories(limit: Int = 5) -> [CategoryStat] {
        Array(categoryStats.prefix(limit))
    }
}

struct CategoryStat: Decodable, Identifiable {

    var id: String { category }

    let category: String
    let count: Int
    let percentage: Int
    let displayName: String
}

struct CommunityHighlight: Decodable, Identifiable {

    let id = UUID()
    let note: String
    let helpfulCount: Int

    enum CodingKeys: String, CodingKey {
        case note
        case helpfulCount
    }
}
