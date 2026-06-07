import Foundation
import FirebaseFirestore

@MainActor
final class MealComboService {
    private let db = Firestore.firestore()

    private func collection(for userId: String) -> CollectionReference {
        db.collection("users").document(userId).collection("mealCombos")
    }

    func fetchCombos(userId: String) async throws -> [MealCombo] {
        let snapshot = try await collection(for: userId)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        return try snapshot.documents.compactMap { try $0.data(as: MealCombo.self) }
    }

    func saveCombo(_ combo: MealCombo, userId: String) async throws {
        _ = try collection(for: userId).addDocument(from: combo)
    }

    func deleteCombo(id: String, userId: String) async throws {
        try await collection(for: userId).document(id).delete()
    }
}
