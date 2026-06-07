import SwiftUI
import Combine
import FirebaseAuth
import FirebaseFirestore

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = AppSettings.shared
    @StateObject private var viewModel = EditProfileViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(L.t("common.name"), text: $viewModel.name)
                        .autocorrectionDisabled()
                    HStack {
                        Text(L.t("common.email"))
                        Spacer()
                        Text(viewModel.email).foregroundColor(.gray)
                    }
                } header: {
                    Text(L.t("profile.personalData"))
                } footer: {
                    Text(L.t("profile.emailHint"))
                }

                if !viewModel.errorMessage.isEmpty {
                    Section {
                        Text(viewModel.errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle(L.t("profile.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isSaving {
                        ProgressView()
                    } else {
                        Button(L.t("common.save")) {
                            Task {
                                await viewModel.save()
                                if viewModel.savedSuccessfully { dismiss() }
                            }
                        }
                        .disabled(!viewModel.canSave)
                    }
                }
            }
            .task { await viewModel.load() }
        }
    }
}

@MainActor
final class EditProfileViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var email: String = ""
    @Published var isSaving: Bool = false
    @Published var errorMessage: String = ""
    @Published var savedSuccessfully: Bool = false

    private var originalName: String = ""
    private let db = Firestore.firestore()

    var canSave: Bool {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return !trimmed.isEmpty && trimmed != originalName && !isSaving
    }

    func load() async {
        guard let user = Auth.auth().currentUser else { return }
        self.email = user.email ?? ""
        do {
            let doc = try await db.collection("users").document(user.uid).getDocument()
            self.name = doc.data()?["name"] as? String ?? ""
            self.originalName = self.name
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func save() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isSaving = true
        defer { isSaving = false }
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        do {
            try await db.collection("users").document(userId).updateData([
                "name": trimmed
            ])
            savedSuccessfully = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
