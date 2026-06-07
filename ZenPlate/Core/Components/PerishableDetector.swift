import Foundation

enum PerishableDetector {

    static let keywords: [String] = [
        "банан", "полуниця", "малина", "чорниця", "ожина", "виноград",
        "персик", "абрикос", "груша", "ківі",
        "салат", "руккола", "шпинат", "крес", "базилік", "м'ята", "мʼята", "мята",
        "петрушка", "кріп", "кінза", "розмарин", "тимʼян",
        "помідор", "огірок", "авокадо", "редис", "кабач",
        "молоко", "вершки", "сметана", "йогурт", "кефір", "ряжанка", "кисломолочний",
        "хліб", "батон", "лаваш", "булка", "круасан",
        "риба", "лосось", "тунець", "креветка", "мідії", "кальмар", "форель",
        "куряче філе", "фарш", "печінка", "гриб"
    ]

    static func isPerishable(_ name: String) -> Bool {
        let lower = name.lowercased()
        
        if let exact = IngredientCatalog.items.first(where: { $0.name.lowercased() == lower }) {
            return exact.isPerishable
        }
        
        if let aliasMatch = IngredientCatalog.items.first(where: {
            $0.aliases.contains { $0.lowercased() == lower }
        }) {
            return aliasMatch.isPerishable
        }

        return keywords.contains { lower.contains($0) }
    }
}
