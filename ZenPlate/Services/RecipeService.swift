import Foundation
import FirebaseFirestore
import FirebaseAuth
import Combine

@MainActor
final class RecipeService: ObservableObject {
    private let db = Firestore.firestore()
    private var recipesRef: CollectionReference { db.collection("recipes") }

    func fetchAllRecipes(limit: Int = 20) async throws -> [Recipe] {
        let snapshot = try await recipesRef
            .whereField("isPublic", isEqualTo: true)
            .order(by: "createdAt", descending: true)
            .limit(to: limit)
            .getDocuments()
        return try snapshot.documents.compactMap { try $0.data(as: Recipe.self) }
    }

    func fetchUserRecipes(userId: String) async throws -> [Recipe] {
        let snapshot = try await recipesRef
            .whereField("authorId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        return try snapshot.documents.compactMap { try $0.data(as: Recipe.self) }
    }

    func fetchFavorites(recipeIds: [String]) async throws -> [Recipe] {
        guard !recipeIds.isEmpty else { return [] }
 
        let chunks = recipeIds.chunked(into: 30)
        var result: [Recipe] = []
        for chunk in chunks {
            let snap = try await recipesRef
                .whereField(FieldPath.documentID(), in: chunk)
                .getDocuments()
            result += try snap.documents.compactMap { try $0.data(as: Recipe.self) }
        }
        return result
    }

    func addRecipe(_ recipe: Recipe) async throws -> String {
        let ref = try recipesRef.addDocument(from: recipe)
        return ref.documentID
    }

    func toggleFavorite(recipeId: String, userId: String, isFavorite: Bool) async throws {
        let userRef = db.collection("users").document(userId)
        try await userRef.updateData([
            "favoriteRecipes": isFavorite
                ? FieldValue.arrayUnion([recipeId])
                : FieldValue.arrayRemove([recipeId])
        ])
    }

    func updateRecipe(_ recipe: Recipe) async throws {
        guard let id = recipe.id else { throw RecipeServiceError.missingId }
        try recipesRef.document(id).setData(from: recipe, merge: false)
    }

    func deleteRecipe(id: String) async throws {
        try await recipesRef.document(id).delete()
    }
}

enum RecipeServiceError: LocalizedError {
    case missingId
    var errorDescription: String? {
        switch self {
        case .missingId: return "Recipe ID is missing"
        }
    }
}

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}
