import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class ShoppingListService: ObservableObject {
    private let db = Firestore.firestore()

    private func collection(for userId: String) -> CollectionReference {
        db.collection("users").document(userId).collection("shoppingLists")
    }

    private func docRef(userId: String, weekStart: Date) -> DocumentReference {
        collection(for: userId).document(Self.weekKey(weekStart))
    }

    static func weekKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date.startOfWeek)
    }

    func fetchList(userId: String, weekStart: Date) async throws -> ShoppingList {
            let snap = try await docRef(userId: userId, weekStart: weekStart).getDocument()
            if snap.exists {
                return try snap.data(as: ShoppingList.self)
            }
            return ShoppingList.empty(weekStart: weekStart)
        }
    
    func fetchPlans(userId: String, from: Date, to: Date) async throws -> [MealPlan] {
        let snapshot = try await collection(for: userId)
            .whereField("date", isGreaterThanOrEqualTo: Timestamp(date: from))
            .whereField("date", isLessThan: Timestamp(date: to))
            .order(by: "date")
            .getDocuments()
        return try snapshot.documents.compactMap { try $0.data(as: MealPlan.self) }
    }

    func saveList(userId: String, list: ShoppingList) async throws {
        try docRef(userId: userId, weekStart: list.weekStart).setData(from: list)
    }
}
