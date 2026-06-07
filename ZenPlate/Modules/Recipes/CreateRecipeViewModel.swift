import Foundation
import Combine
import FirebaseAuth
import FirebaseStorage
import SwiftUI

@MainActor
final class CreateRecipeViewModel: ObservableObject {

    let editingRecipe: Recipe?

    @Published var title: String = ""
    @Published var description: String = ""
    @Published var imageURL: String = ""
    @Published var category: RecipeCategory = .main
    @Published var cookingTime: Int = 30
    @Published var servings: Int = 2
    @Published var isPublic: Bool = true

    @Published var ingredients: [Ingredient] = [Ingredient(name: "", amount: 0, unit: "г")]
    @Published var steps: [String] = [""]

    @Published var isSaving: Bool = false
    @Published var errorMessage: String?
    @Published var savedSuccessfully: Bool = false
    @Published var savedRecipe: Recipe? = nil

    @Published var selectedImage: UIImage? = nil
    @Published var selectedImageData: Data? = nil
    @Published var isUploadingImage: Bool = false

    private let recipeService = RecipeService()

    var isEditMode: Bool { editingRecipe != nil }

    init(editing recipe: Recipe? = nil) {
        self.editingRecipe = recipe
        if let r = recipe {
            self.title       = r.title
            self.description = r.description
            self.category    = RecipeCategory(rawValue: r.category) ?? .main
            self.cookingTime = r.cookingTime
            self.servings    = r.servings
            self.isPublic    = r.isPublic
            self.ingredients = r.ingredients.isEmpty
                ? [Ingredient(name: "", amount: 0, unit: "г")] : r.ingredients
            self.steps       = r.steps.isEmpty ? [""] : r.steps
            self.imageURL    = r.imageURL ?? ""
        }
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
        && !ingredients.filter { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }.isEmpty
        && !steps.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.isEmpty
    }

    func addIngredient() {
        ingredients.append(Ingredient(name: "", amount: 0, unit: "г"))
    }
    func removeIngredient(at offsets: IndexSet) {
        ingredients.remove(atOffsets: offsets)
        if ingredients.isEmpty { addIngredient() }
    }

    func addStep() { steps.append("") }
    func removeStep(at offsets: IndexSet) {
        steps.remove(atOffsets: offsets)
        if steps.isEmpty { steps = [""] }
    }

    func setMainIngredient(id: String) {
        for i in ingredients.indices {
            ingredients[i].isMain = (ingredients[i].id == id)
        }
    }

    private func uploadImageToStorage(userId: String) async throws -> String? {
        guard let data = selectedImageData else { return nil }
        let compressed = UIImage(data: data)?.jpegData(compressionQuality: 0.75) ?? data
        let filename = "\(UUID().uuidString).jpg"
        let storageRef = Storage.storage().reference()
            .child("recipe_images/\(userId)/\(filename)")

        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"

        _ = try await storageRef.putDataAsync(compressed, metadata: metadata)
        let downloadURL = try await storageRef.downloadURL()
        return downloadURL.absoluteString
    }

    func save() async {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Користувач не авторизований"
            return
        }
        isSaving = true
        defer { isSaving = false }

        let uploadedURL: String?
        do {
            uploadedURL = try await uploadImageToStorage(userId: userId)
        } catch {
            errorMessage = "Помилка завантаження фото: \(error.localizedDescription)"
            return
        }
        let finalImageURL = uploadedURL ?? (imageURL.isEmpty ? nil : imageURL)

        let cleanedIngredients = ingredients.filter {
            !$0.name.trimmingCharacters(in: .whitespaces).isEmpty
        }
        let cleanedSteps = steps
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        if let existing = editingRecipe {
            var updated = existing
            updated.title       = title.trimmingCharacters(in: .whitespaces)
            updated.description = description.trimmingCharacters(in: .whitespaces)
            updated.imageURL    = finalImageURL
            updated.category    = category.rawValue
            updated.cookingTime = cookingTime
            updated.servings    = servings
            updated.isPublic    = isPublic
            updated.ingredients = cleanedIngredients
            updated.steps       = cleanedSteps
            do {
                try await recipeService.updateRecipe(updated)
                savedRecipe = updated
                savedSuccessfully = true
            } catch {
                errorMessage = error.localizedDescription
            }
        } else {
            let recipe = Recipe(
                id: nil,
                title: title.trimmingCharacters(in: .whitespaces),
                description: description.trimmingCharacters(in: .whitespaces),
                imageURL: finalImageURL,
                category: category.rawValue,
                ingredients: cleanedIngredients,
                steps: cleanedSteps,
                cookingTime: cookingTime,
                servings: servings,
                authorId: userId,
                isPublic: isPublic,
                createdAt: Date()
            )
            do {
                _ = try await recipeService.addRecipe(recipe)
                savedSuccessfully = true
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
