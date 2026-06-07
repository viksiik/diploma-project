import Foundation
import FirebaseFirestore

struct MealCombo: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var breakfast: [String] 
    var lunch: [String]
    var dinner: [String]
    var createdAt: Date

    var isEmpty: Bool {
        breakfast.isEmpty && lunch.isEmpty && dinner.isEmpty
    }

    var totalCount: Int {
        breakfast.count + lunch.count + dinner.count
    }

    func recipeIds(for type: MealType) -> [String] {
        switch type {
        case .breakfast: return breakfast
        case .lunch:     return lunch
        case .dinner:    return dinner
        }
    }
}
