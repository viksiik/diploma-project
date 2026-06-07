import Foundation
import FirebaseAuth
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var userName: String = ""
    @Published var allRecipes: [Recipe] = []
    @Published var favoriteRecipes: [Recipe] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let recipeService = RecipeService()
    private let userService = UserService()

    func loadHomeData() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }

        let loadedProfile = await userService.fetchProfile(userId: userId)
        self.userName = loadedProfile.name

        do {
            self.allRecipes = try await recipeService.fetchAllRecipes(limit: 20)
        } catch {
            print("HomeViewModel recipes error:", error)
        }

        do {
            self.favoriteRecipes = try await recipeService.fetchFavorites(
                recipeIds: loadedProfile.favoriteRecipes
            )
        } catch {
            print("HomeViewModel favorites error:", error)
        }
    }
}
