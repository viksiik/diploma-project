import SwiftUI

struct CustomTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.bold())
                .foregroundColor(.gray.opacity(0.7))
                .padding(.horizontal, AppPadding.small)

            HStack {
                Image(systemName: icon)
                    .foregroundColor(AppColor.primaryBlue)
                    .frame(width: 20)

                if isSecure {
                    SecureField(placeholder, text: $text)
                        .autocorrectionDisabled()
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(autocapitalization)
                        .autocorrectionDisabled()
                }
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(AppRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.large)
                    .stroke(Color(UIColor.separator).opacity(0.5), lineWidth: 1)
            )
        }
    }
}
