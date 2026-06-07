import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore
import SwiftUI

@MainActor
final class AuthManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    @Published var currentUser: User?

    private let db = Firestore.firestore()

    private func mapError(_ error: Error) -> String {
        let code = (error as NSError).code
        switch AuthErrorCode(rawValue: code) {
        case .invalidEmail:
            return L.t("auth.error.invalidEmail")
        case .wrongPassword, .invalidCredential:
            return L.t("auth.error.wrongPassword")
        case .userNotFound:
            return L.t("auth.error.userNotFound")
        case .emailAlreadyInUse:
            return L.t("auth.error.emailInUse")
        case .weakPassword:
            return L.t("auth.error.weakPassword")
        case .networkError:
            return L.t("auth.error.networkError")
        case .tooManyRequests:
            return L.t("auth.error.tooManyRequests")
        default:
            return L.t("auth.error.unknown")
        }
    }

    init() {

        if !AppSettings.shared.rememberMe {
            try? Auth.auth().signOut()
            self.isAuthenticated = false
        } else {
            self.currentUser = Auth.auth().currentUser
            self.isAuthenticated = Auth.auth().currentUser != nil
        }
    }

    func signUp(email: String, password: String, name: String) {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = ""

        Task {
            do {
                let result = try await Auth.auth().createUser(withEmail: email, password: password)
                try await db.collection("users").document(result.user.uid).setData([
                    "name": name,
                    "email": email,
                    "favoriteRecipes": [],
                    "createdAt": Timestamp(date: Date())
                ])
                self.currentUser = result.user
                self.isAuthenticated = true
            } catch {
                self.errorMessage = self.mapError(error)
            }
            self.isLoading = false
        }
    }

    func signIn(email: String, password: String) {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = ""

        Task {
            do {
                let result = try await Auth.auth().signIn(withEmail: email, password: password)
                self.currentUser = result.user
                self.isAuthenticated = true
            } catch {
                self.errorMessage = self.mapError(error)
            }
            self.isLoading = false
        }
    }

    func signOut() {
        try? Auth.auth().signOut()
        self.currentUser = nil
        self.isAuthenticated = false
    }

    func resetPassword(email: String) async -> Bool {
        guard !email.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
            return true
        } catch {
            self.errorMessage = mapError(error)
            return false
        }
    }
}
