import Foundation
import Combine
import FirebaseAuth

@MainActor
final class ShoppingListViewModel: ObservableObject {
    @Published var weekStart: Date
    @Published private(set) var items: [ShoppingItem] = []
    @Published var isLoading: Bool = false
    @Published var isGenerating: Bool = false
    @Published var errorMessage: String?
    @Published var lastGeneratedAt: Date?

    private let shoppingService = ShoppingListService()
    private let mealPlanService = MealPlanService()
    private let recipeService = RecipeService()

    init() {
        self.weekStart = Date().startOfWeek
    }

    var weekRangeLabel: String {
        let f = DateFormatter()
        f.dateFormat = "d MMM"
        f.locale = AppSettings.shared.language.locale
        return "\(f.string(from: weekStart)) — \(f.string(from: weekStart.adding(days: 6)))"
    }

    var totalItems: Int { items.count }
    var checkedCount: Int { items.filter { $0.isChecked }.count }

    var groupedItems: [(category: IngredientCategory, items: [ShoppingItem])] {
        let grouped = Dictionary(grouping: items) {
            IngredientCategory(rawValue: $0.category) ?? .other
        }
        return IngredientCategory.allCases.compactMap { cat in
            guard let items = grouped[cat], !items.isEmpty else { return nil }
            let sorted = items.sorted { lhs, rhs in
                if lhs.isChecked != rhs.isChecked { return !lhs.isChecked }
                return lhs.name.localizedCompare(rhs.name) == .orderedAscending
            }
            return (cat, sorted)
        }
    }

    func previousWeek()    { weekStart = weekStart.adding(days: -7); Task { await load() } }
    func nextWeek()        { weekStart = weekStart.adding(days: 7);  Task { await load() } }
    func goToCurrentWeek() { weekStart = Date().startOfWeek;         Task { await load() } }
    func currentWeek()  { weekStart = Date().startOfWeek;         Task { await load() } }


    func load() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let list = try await shoppingService.fetchList(userId: userId, weekStart: weekStart)
            self.items = list.items
            self.lastGeneratedAt = list.lastGeneratedAt
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func generateFromPlan() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isGenerating = true
        defer { isGenerating = false }

        do {
            let weekEndExclusive = weekStart.adding(days: 7)
            let plans = try await mealPlanService.fetchPlans(
                userId: userId, from: weekStart, to: weekEndExclusive
            )

            var usage: [(recipeId: String, planDate: Date)] = []
            for plan in plans {
                for id in plan.breakfast + plan.lunch + plan.dinner {
                    usage.append((id, plan.date))
                }
            }

            let manualItems = items.filter { $0.isManual }
            // Preserve checked-state of previously generated items (keyed by canonical name)
            let oldAutoByKey: [String: ShoppingItem] = Dictionary(
                uniqueKeysWithValues: items
                    .filter { !$0.isManual }
                    .map { (IngredientNormalizer.aggregationKey(name: $0.name, unit: $0.unit), $0) }
            )

            guard !usage.isEmpty else {
                self.items = manualItems
                try await save(userId: userId, regenerated: true)
                return
            }

            let recipeIds = Array(Set(usage.map { $0.recipeId }))
            let recipes = try await recipeService.fetchFavorites(recipeIds: recipeIds)
            let recipeById = Dictionary(uniqueKeysWithValues:
                recipes.compactMap { r -> (String, Recipe)? in
                    guard let id = r.id else { return nil }
                    return (id, r)
                }
            )

            // aggregated[key] = merged ShoppingItem.
            // key = "<matchKey>|<unit>" — matchKey is the stripped stem so that
            // "яєчко", "яйця", "яйце" all share the same key.
            var aggregated: [String: ShoppingItem] = [:]

            for entry in usage {
                guard let recipe = recipeById[entry.recipeId] else { continue }
                for ing in recipe.ingredients {
                    // canonical = proper display name ("яєчко" → "яйце")
                    let displayName = IngredientNormalizer.canonical(ing.name)
                    let unitNorm    = ing.unit.lowercased().trimmingCharacters(in: .whitespaces)
                    // primaryKey uses matchKey (stem) so declension variants merge
                    let primaryKey  = IngredientNormalizer.aggregationKey(name: ing.name, unit: ing.unit)

                    // Fuzzy fallback: if stem key not found, check all existing stems
                    // for similarity (catches words not yet in the synonym dict).
                    let key: String
                    if aggregated[primaryKey] != nil {
                        key = primaryKey
                    } else if let similar = aggregated.keys.first(where: { existing in
                        let parts = existing.split(separator: "|", maxSplits: 1)
                        guard parts.count == 2, String(parts[1]) == unitNorm else { return false }
                        return IngredientNormalizer.areSimilar(ing.name, String(parts[0]))
                    }) {
                        key = similar
                    } else {
                        key = primaryKey
                    }

                    if var existing = aggregated[key] {
                        existing.amount = round2(existing.amount + ing.amount)
                        if !existing.sourceRecipeIds.contains(entry.recipeId) {
                            existing.sourceRecipeIds.append(entry.recipeId)
                        }
                        if let earliest = existing.earliestUseDate {
                            if entry.planDate < earliest { existing.earliestUseDate = entry.planDate }
                        } else {
                            existing.earliestUseDate = entry.planDate
                        }
                        aggregated[key] = existing
                    } else {
                        // Use the canonical (display) name, not the raw variant
                        aggregated[key] = ShoppingItem(
                            name: displayName,
                            amount: round2(ing.amount),
                            unit: ing.unit,
                            category: resolvedCategory(name: ing.name, fallback: ing.category),
                            isChecked: false,
                            isManual: false,
                            sourceRecipeIds: [entry.recipeId],
                            earliestUseDate: entry.planDate
                        )
                    }
                }
            }

            var generated = aggregated.values.map { item -> ShoppingItem in
                let key = IngredientNormalizer.aggregationKey(name: item.name, unit: item.unit)
                var copy = item
                if let old = oldAutoByKey[key],
                   abs(old.amount - item.amount) < 0.001 {
                    copy.isChecked = old.isChecked
                }
                return copy
            }

            generated.sort { lhs, rhs in
                if lhs.isPerishable != rhs.isPerishable {
                    return lhs.isPerishable && !rhs.isPerishable
                }
                if lhs.isPerishable && rhs.isPerishable {
                    let l = lhs.earliestUseDate ?? .distantFuture
                    let r = rhs.earliestUseDate ?? .distantFuture
                    if l != r { return l < r }
                }
                return lhs.name.localizedCompare(rhs.name) == .orderedAscending
            }

            self.items = generated + manualItems
            try await save(userId: userId, regenerated: true)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleChecked(_ item: ShoppingItem) async {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[idx].isChecked.toggle()
        await persist()
    }

    func addManualItem(name: String, amount: Double, unit: String, category: IngredientCategory) async {
        let item = ShoppingItem(
            name: name, amount: amount, unit: unit,
            category: category.rawValue,
            isManual: true
        )
        items.append(item)
        await persist()
    }

    func removeItem(_ item: ShoppingItem) async {
        items.removeAll { $0.id == item.id }
        await persist()
    }

    func clearChecked() async {
        items.removeAll { $0.isChecked }
        await persist()
    }

    func clearAll() async {
        items = []
        await persist()
    }

    private func persist() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        do { try await save(userId: userId, regenerated: false) }
        catch { errorMessage = error.localizedDescription }
    }

    private func save(userId: String, regenerated: Bool) async throws {
        let list = ShoppingList(
            id: ShoppingListService.weekKey(weekStart),
            weekStart: weekStart,
            items: items,
            lastGeneratedAt: regenerated ? Date() : lastGeneratedAt
        )
        try await shoppingService.saveList(userId: userId, list: list)
        if regenerated { lastGeneratedAt = list.lastGeneratedAt }
    }

    private func round2(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }

    /// Повертає категорію інгредієнта: спочатку шукає по назві в каталозі,
    /// якщо не знайдено — повертає fallback (зі збережених даних рецепту).
    private func resolvedCategory(name: String, fallback: String) -> String {
        if fallback != IngredientCategory.other.rawValue {
            return fallback
        }
        let canonical = IngredientNormalizer.canonical(name)
        if let match = IngredientCatalog.search(canonical, limit: 1).first {
            return match.category.rawValue
        }
        if let match = IngredientCatalog.search(name, limit: 1).first {
            return match.category.rawValue
        }
        return fallback
    }
}
