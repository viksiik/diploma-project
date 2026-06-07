import Foundation
import Combine
import FirebaseAuth

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var email: String = ""
    @Published var isLoading: Bool = false

    private let userService = UserService()

    var initials: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let parts = trimmed.split(separator: " ").prefix(2)
        let init1 = parts.compactMap { $0.first.map(String.init) }.joined()
        return init1.isEmpty ? "👤" : init1.uppercased()
    }

    func load() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let profile = try await userService.fetchProfile(userId: userId)
            self.name = profile.name
            self.email = profile.email
        } catch {
            print("Profile load error:", error)
        }
    }
}
