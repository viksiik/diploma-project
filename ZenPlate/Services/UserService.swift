import Foundation
import FirebaseFirestore
import Combine

@MainActor
final class UserService: ObservableObject {
    private let db = Firestore.firestore()

    func fetchProfile(userId: String) async -> UserProfile {
        guard
            let document = try? await db.collection("users").document(userId).getDocument(),
            document.exists,
            let profile = try? document.data(as: UserProfile.self)
        else {
            return UserProfile(name: "", email: "", favoriteRecipes: [], createdAt: Date())
        }
        return profile
    }
}
