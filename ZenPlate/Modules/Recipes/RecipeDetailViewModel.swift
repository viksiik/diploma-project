import Foundation
import Combine
import FirebaseAuth

@MainActor
final class RecipeDetailViewModel: ObservableObject {
    @Published private(set) var originalRecipe: Recipe

    @Published var scalingFactor: Double = 1.0
    @Published var isFavorite: Bool = false
    @Published var isProcessingFavorite: Bool = false
    @Published var isDeleting: Bool = false
    @Published var errorMessage: String?

    private let recipeService = RecipeService()
    private let userService = UserService()

    var isAuthor: Bool {
        guard let uid = Auth.auth().currentUser?.uid else { return false }
        return originalRecipe.authorId == uid
    }

    init(recipe: Recipe) {
        self.originalRecipe = recipe
    }

    var displayedServings: Int {
        max(1, Int((Double(originalRecipe.servings) * scalingFactor).rounded()))
    }

    var scaledIngredients: [Ingredient] {
        originalRecipe.ingredients.map { ing in
            var copy = ing
            copy.amount = round2(ing.amount * scalingFactor)
            return copy
        }
    }

    func updateServings(_ newServings: Int) {
        guard originalRecipe.servings > 0 else { return }
        scalingFactor = Double(newServings) / Double(originalRecipe.servings)
    }

    func rescaleByMainIngredient(newAmount: Double) {
        guard let main = originalRecipe.ingredients.first(where: { $0.isMain }),
              main.amount > 0, newAmount > 0 else { return }
        scalingFactor = newAmount / main.amount
    }

    func resetScaling() { scalingFactor = 1.0 }

    func loadFavoriteState() async {
        guard let userId = Auth.auth().currentUser?.uid,
              let recipeId = originalRecipe.id else { return }
        do {
            let profile = try await userService.fetchProfile(userId: userId)
            self.isFavorite = profile.favoriteRecipes.contains(recipeId)
        } catch {
            print("loadFavoriteState error:", error)
        }
    }

    func toggleFavorite() async {
        guard let userId = Auth.auth().currentUser?.uid,
              let recipeId = originalRecipe.id else { return }
        isProcessingFavorite = true
        defer { isProcessingFavorite = false }

        let newValue = !isFavorite
        do {
            try await recipeService.toggleFavorite(
                recipeId: recipeId, userId: userId, isFavorite: newValue
            )
            self.isFavorite = newValue
        } catch {
            print("toggleFavorite error:", error)
        }
    }

    func applyEdit(_ updated: Recipe) {
        originalRecipe = updated
    }

    func deleteRecipe() async -> Bool {
        guard let id = originalRecipe.id else { return false }
        isDeleting = true
        defer { isDeleting = false }
        do {
            try await recipeService.deleteRecipe(id: id)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func round2(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }
}
