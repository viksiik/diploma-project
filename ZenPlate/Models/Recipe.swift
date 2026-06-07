import Foundation
import FirebaseFirestore

struct Recipe: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var title: String
    var description: String
    var imageURL: String?
    var category: String
    var ingredients: [Ingredient]
    var steps: [String]
    var cookingTime: Int
    var servings: Int
    var authorId: String
    var isPublic: Bool
    var createdAt: Date
}

struct Ingredient: Codable, Hashable, Identifiable {
    var id: String
    var name: String
    var amount: Double
    var unit: String
    var category: String
    var isMain: Bool

    init(
        id: String = UUID().uuidString,
        name: String,
        amount: Double,
        unit: String,
        category: String = IngredientCategory.other.rawValue,
        isMain: Bool = false
    ) {
        self.id = id
        self.name = name
        self.amount = amount
        self.unit = unit
        self.category = category
        self.isMain = isMain
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id       = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.name     = try c.decode(String.self, forKey: .name)
        self.amount   = try c.decode(Double.self, forKey: .amount)
        self.unit     = try c.decode(String.self, forKey: .unit)
        self.category = (try? c.decode(String.self, forKey: .category))
                        ?? IngredientCategory.other.rawValue
        self.isMain   = (try? c.decode(Bool.self, forKey: .isMain)) ?? false
    }
}
