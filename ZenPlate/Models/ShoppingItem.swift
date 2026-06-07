import Foundation

struct ShoppingItem: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var amount: Double
    var unit: String
    var category: String
    var isChecked: Bool
    var isManual: Bool
    var sourceRecipeIds: [String]
    var earliestUseDate: Date?

    var isPerishable: Bool {
        PerishableDetector.isPerishable(name)
    }

    var displayAmount: String {
        guard amount > 0 else { return "" }
        if amount.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(amount)) \(unit)"
        }
        return String(format: "%.1f %@", amount, unit)
    }

    init(
        id: String = UUID().uuidString,
        name: String,
        amount: Double,
        unit: String,
        category: String,
        isChecked: Bool = false,
        isManual: Bool = false,
        sourceRecipeIds: [String] = [],
        earliestUseDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.amount = amount
        self.unit = unit
        self.category = category
        self.isChecked = isChecked
        self.isManual = isManual
        self.sourceRecipeIds = sourceRecipeIds
        self.earliestUseDate = earliestUseDate
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        self.name = try c.decode(String.self, forKey: .name)
        self.amount = try c.decode(Double.self, forKey: .amount)
        self.unit = try c.decode(String.self, forKey: .unit)
        self.category = try c.decode(String.self, forKey: .category)
        self.isChecked = (try? c.decode(Bool.self, forKey: .isChecked)) ?? false
        self.isManual = (try? c.decode(Bool.self, forKey: .isManual)) ?? false
        self.sourceRecipeIds = (try? c.decode([String].self, forKey: .sourceRecipeIds)) ?? []
        self.earliestUseDate = try? c.decode(Date.self, forKey: .earliestUseDate)
    }

    enum CodingKeys: String, CodingKey {
        case id, name, amount, unit, category,
             isChecked, isManual, sourceRecipeIds, earliestUseDate
    }
}
