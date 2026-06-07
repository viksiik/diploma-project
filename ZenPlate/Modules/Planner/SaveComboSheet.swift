import SwiftUI

struct SaveComboSheet: View {
    @Binding var isPresented: Bool
    let onSave: (String) -> Void

    @State private var name = ""
    @FocusState private var isFocused: Bool

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L.t("combo.nameLabel"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppColor.textMain)

                    TextField(L.t("combo.namePlaceholder"), text: $name)
                        .font(.body)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .strokeBorder(
                                            isFocused ? AppColor.primaryBlue : Color.clear,
                                            lineWidth: 1.5
                                        )
                                )
                        )
                        .focused($isFocused)
                        .autocapitalization(.sentences)
                        .submitLabel(.done)
                        .onSubmit {
                            if canSave {
                                onSave(name)
                                isPresented = false
                            }
                        }
                }

                Text(L.t("combo.saveHint"))
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()
            }
            .padding(24)
            .navigationTitle(L.t("combo.saveTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("common.cancel")) { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L.t("common.save")) {
                        onSave(name)
                        isPresented = false
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                }
            }
            .onAppear { isFocused = true }
        }
        .presentationDetents([.height(260)])
        .presentationDragIndicator(.visible)
    }
}
