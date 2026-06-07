import Foundation
import FirebaseFirestore

struct MealPlan: Codable, Identifiable {
    @DocumentID var id: String?
    var date: Date
    var breakfast: [String]
    var lunch: [String]
    var dinner: [String]

    func recipeIds(for type: MealType) -> [String] {
        switch type {
        case .breakfast: return breakfast
        case .lunch:     return lunch
        case .dinner:    return dinner
        }
    }

    static func empty(for date: Date) -> MealPlan {
        MealPlan(
            id: MealPlanService.dateKey(date),
            date: date,
            breakfast: [],
            lunch: [],
            dinner: []
        )
    }
}
