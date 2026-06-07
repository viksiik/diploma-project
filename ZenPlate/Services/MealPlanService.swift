import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class MealPlanService: ObservableObject {
    private let db = Firestore.firestore()

    private func collection(for userId: String) -> CollectionReference {
        db.collection("users").document(userId).collection("mealPlan")
    }

    private func docRef(userId: String, date: Date) -> DocumentReference {
        collection(for: userId).document(Self.dateKey(date))
    }

    static func dateKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")

        return formatter.string(from: date)
    }

    func fetchPlan(userId: String, date: Date) async throws -> MealPlan {
        let snapshot = try await docRef(userId: userId, date: date).getDocument()
        if snapshot.exists {
            return try snapshot.data(as: MealPlan.self)
        }
        return MealPlan.empty(for: date)
    }
    
    func fetchPlans(userId: String, from: Date, to: Date) async throws -> [MealPlan] {
        let fromKey = Self.dateKey(from)
        let toKey = Self.dateKey(to)
        let snapshot = try await collection(for: userId)
            .whereField(FieldPath.documentID(), isGreaterThanOrEqualTo: fromKey)
            .whereField(FieldPath.documentID(), isLessThanOrEqualTo: toKey)
            .getDocuments()
        return try snapshot.documents.compactMap { try $0.data(as: MealPlan.self) }
    }

    func addRecipe(userId: String, date: Date, recipeId: String, mealType: MealType) async throws {
        let ref = docRef(userId: userId, date: date)
        let snapshot = try await ref.getDocument()

        if snapshot.exists {
            try await ref.updateData([
                mealType.rawValue: FieldValue.arrayUnion([recipeId])
            ])
        } else {

            var plan = MealPlan.empty(for: date)
            switch mealType {
            case .breakfast: plan.breakfast = [recipeId]
            case .lunch:     plan.lunch = [recipeId]
            case .dinner:    plan.dinner = [recipeId]
            }
            try ref.setData(from: plan)
        }
    }

    func removeRecipe(userId: String, date: Date, recipeId: String, mealType: MealType) async throws {
        try await docRef(userId: userId, date: date).updateData([
            mealType.rawValue: FieldValue.arrayRemove([recipeId])
        ])
    }
}
