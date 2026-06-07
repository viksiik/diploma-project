import Foundation
import Combine
import FirebaseAuth

@MainActor
final class PlanViewModel: ObservableObject {
    @Published var selectedDate: Date
    @Published var weekStart: Date
    @Published private(set) var currentPlan: MealPlan?
    @Published private(set) var recipeCache: [String: Recipe] = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    @Published var servingsOverride: [String: Int] = [:]

    private let mealPlanService = MealPlanService()
    private let recipeService = RecipeService()
    private let comboService = MealComboService()

    @Published var savedCombos: [MealCombo] = []
    @Published var isSavingCombo: Bool = false
    @Published var isLoadingCombos: Bool = false

    init() {
        let today = Date().startOfDay
        self.selectedDate = today
        self.weekStart = today.startOfWeek
    }

    var weekDays: [Date] {
        (0..<7).map { weekStart.adding(days: $0) }
    }

    var weekRangeLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        formatter.locale = AppSettings.shared.language.locale
        let end = weekStart.adding(days: 6)
        return "\(formatter.string(from: weekStart)) — \(formatter.string(from: end))"
    }

    var selectedDateLabel: String {
        let formatter = DateFormatter()
        formatter.locale = AppSettings.shared.language.locale
        if selectedDate.isSameDay(as: Date()) { return L.t("common.today") }
        formatter.dateFormat = "EEEE, d MMMM"
        return formatter.string(from: selectedDate).capitalized
    }

    func recipes(for mealType: MealType) -> [Recipe] {
        guard let plan = currentPlan else { return [] }
        return plan.recipeIds(for: mealType).compactMap { recipeCache[$0] }
    }

    func selectDate(_ date: Date) {
        selectedDate = date.startOfDay
        servingsOverride = [:]
        Task { await loadPlan() }
    }


    func servings(for recipeId: String) -> Int {
        if let override = servingsOverride[recipeId] { return override }
        return recipeCache[recipeId]?.servings ?? 1
    }

    func updateServings(for recipeId: String, delta: Int) {
        let current = servings(for: recipeId)
        servingsOverride[recipeId] = max(1, current + delta)
    }

    func goToPreviousWeek() {
        weekStart = weekStart.adding(days: -7)
    }

    func goToNextWeek() {
        weekStart = weekStart.adding(days: 7)
    }

    func goToToday() {
        let today = Date().startOfDay
        weekStart = today.startOfWeek
        selectedDate = today
        Task { await loadPlan() }
    }


    func loadPlan() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let plan = try await mealPlanService.fetchPlan(userId: userId, date: selectedDate)
            self.currentPlan = plan

            let allIds = Set(plan.breakfast + plan.lunch + plan.dinner)
            let missing = allIds.filter { recipeCache[$0] == nil }
            if !missing.isEmpty {
                let recipes = try await recipeService.fetchFavorites(recipeIds: Array(missing))
                for r in recipes { if let id = r.id { recipeCache[id] = r } }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addRecipe(_ recipe: Recipe, to mealType: MealType) async {
        guard let userId = Auth.auth().currentUser?.uid,
              let recipeId = recipe.id else { return }
        do {
            try await mealPlanService.addRecipe(
                userId: userId, date: selectedDate,
                recipeId: recipeId, mealType: mealType
            )
            recipeCache[recipeId] = recipe
            await loadPlan()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func removeRecipe(_ recipeId: String, from mealType: MealType) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        do {
            try await mealPlanService.removeRecipe(
                userId: userId, date: selectedDate,
                recipeId: recipeId, mealType: mealType
            )
            await loadPlan()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    var currentPlanIsEmpty: Bool {
        guard let plan = currentPlan else { return true }
        return plan.breakfast.isEmpty && plan.lunch.isEmpty && plan.dinner.isEmpty
    }

    func loadCombos() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoadingCombos = true
        defer { isLoadingCombos = false }
        do {
            savedCombos = try await comboService.fetchCombos(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveCurrentAsCombo(name: String) async {
        guard let userId = Auth.auth().currentUser?.uid,
              let plan = currentPlan else { return }
        isSavingCombo = true
        defer { isSavingCombo = false }
        let combo = MealCombo(
            id: nil,
            name: name.trimmingCharacters(in: .whitespaces),
            breakfast: plan.breakfast,
            lunch: plan.lunch,
            dinner: plan.dinner,
            createdAt: Date()
        )
        do {
            try await comboService.saveCombo(combo, userId: userId)
            await loadCombos()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func applyCombo(_ combo: MealCombo) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
  
        let allPairs: [(String, MealType)] =
            combo.breakfast.map { ($0, .breakfast) } +
            combo.lunch.map { ($0, .lunch) } +
            combo.dinner.map { ($0, .dinner) }
        do {
            for (recipeId, mealType) in allPairs {
                try await mealPlanService.addRecipe(
                    userId: userId, date: selectedDate,
                    recipeId: recipeId, mealType: mealType
                )
            }
            await loadPlan()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteCombo(_ combo: MealCombo) async {
        guard let userId = Auth.auth().currentUser?.uid,
              let id = combo.id else { return }
        do {
            try await comboService.deleteCombo(id: id, userId: userId)
            savedCombos.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
