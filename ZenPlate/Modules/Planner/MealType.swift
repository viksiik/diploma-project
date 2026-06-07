import Foundation

enum MealType: String, CaseIterable, Codable, Identifiable {
    case breakfast, lunch, dinner

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: return L.t("meal.breakfast")
        case .lunch:     return L.t("meal.lunch")
        case .dinner:    return L.t("meal.dinner")
        }
    }

    var icon: String {
        switch self {
        case .breakfast: return "sun.max.fill"
        case .lunch:     return "sun.haze.fill"
        case .dinner:    return "moon.stars.fill"
        }
    }

    var accentColor: String {
        switch self {
        case .breakfast: return "FFB347"
        case .lunch:     return "4FC3F7"
        case .dinner:    return "7C4DFF"
        }
    }
}
