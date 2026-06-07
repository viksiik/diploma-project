import Foundation

enum RecipeCategory: String, CaseIterable, Identifiable, Codable {
    case breakfast, main, dessert, vegan, soup, snack

    var id: String { rawValue }
    var title: String {
        switch self {
        case .breakfast: return L.t("category.recipe.breakfast")
        case .main:      return L.t("category.recipe.main")
        case .dessert:   return L.t("category.recipe.dessert")
        case .vegan:     return L.t("category.recipe.vegan")
        case .soup:      return L.t("category.recipe.soup")
        case .snack:     return L.t("category.recipe.snack")
        }
    }
    var icon: String {
        switch self {
        case .breakfast: return "sun.max.fill"
        case .main:      return "fork.knife"
        case .dessert:   return "birthday.cake.fill"
        case .vegan:     return "leaf.fill"
        case .soup:      return "drop.fill"
        case .snack:     return "takeoutbag.and.cup.and.straw.fill"
        }
    }
}

enum IngredientCategory: String, CaseIterable, Identifiable, Codable {
    case vegetables, fruits, dairy, meat, fish, grains, bakery, spices, other

    var id: String { rawValue }
    var title: String {
        switch self {
        case .vegetables: return L.t("category.ingredient.vegetables")
        case .fruits:     return L.t("category.ingredient.fruits")
        case .dairy:      return L.t("category.ingredient.dairy")
        case .meat:       return L.t("category.ingredient.meat")
        case .fish:       return L.t("category.ingredient.fish")
        case .grains:     return L.t("category.ingredient.grains")
        case .bakery:     return L.t("category.ingredient.bakery")
        case .spices:     return L.t("category.ingredient.spices")
        case .other:      return L.t("category.ingredient.other")
        }
    }
}
