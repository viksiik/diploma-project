import Foundation
import FirebaseFirestore

struct AcademyVideo: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var title: String
    var description: String
    var thumbnailURL: String
    var videoURL: String
    var duration: Int
    var category: String
    var difficulty: String   
    var chefName: String?
    var viewCount: Int
    var createdAt: Date
    var isFeatured: Bool

    var formattedDuration: String {
        let m = duration / 60, s = duration % 60
        return String(format: "%d:%02d", m, s)
    }
}

enum AcademyCategory: String, CaseIterable, Identifiable, Codable {
    case basics, knife, techniques, baking, desserts, drinks, tips

    var id: String { rawValue }
    var title: String {
        switch self {
        case .basics:     return L.t("academy.category.basics")
        case .knife:      return L.t("academy.category.knife")
        case .techniques: return L.t("academy.category.techniques")
        case .baking:     return L.t("academy.category.baking")
        case .desserts:   return L.t("academy.category.desserts")
        case .drinks:     return L.t("academy.category.drinks")
        case .tips:       return L.t("academy.category.tips")
        }
    }
    var icon: String {
        switch self {
        case .basics:     return "graduationcap.fill"
        case .knife:      return "scissors"
        case .techniques: return "frying.pan.fill"
        case .baking:     return "birthday.cake.fill"
        case .desserts:   return "fork.knife"
        case .drinks:     return "cup.and.saucer.fill"
        case .tips:       return "lightbulb.fill"
        }
    }
}

enum VideoDifficulty: String, CaseIterable, Identifiable, Codable {
    case beginner, intermediate, advanced
    var id: String { rawValue }
    var title: String {
        switch self {
        case .beginner:     return L.t("difficulty.beginner")
        case .intermediate: return L.t("difficulty.intermediate")
        case .advanced:     return L.t("difficulty.advanced")
        }
    }
    var hexColor: String {
        switch self {
        case .beginner:     return "4CAF50"
        case .intermediate: return "FF9800"
        case .advanced:     return "F44336"
        }
    }
}
