import Foundation

struct CatalogIngredient: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let defaultUnit: String
    let category: IngredientCategory
    let isPerishable: Bool
    let aliases: [String]      
}
