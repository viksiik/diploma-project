import SwiftUI

struct CustomInputField: View {
    var label: String
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
            
            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
    }
}

struct SocialLoginView: View {
    var body: some View {
        VStack(spacing: 15) {
            Text("Sign up with")
                .font(.caption)
                .foregroundColor(.gray)
            
            HStack(spacing: 25) {
                SocialIcon(name: "f.circle.fill")
                SocialIcon(name: "t.circle.fill")
                SocialIcon(name: "g.circle.fill")
                SocialIcon(name: "applelogo")
            }
            .foregroundColor(AppColor.primaryBlue)
        }
    }
}

struct SocialIcon: View {
    var name: String
    var body: some View {
        Image(systemName: name)
            .font(.title2)
            .padding(10)
            .background(Circle().stroke(Color.gray.opacity(0.2)))
    }
}

struct CheckboxStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                .foregroundColor(configuration.isOn ? AppColor.primaryBlue : .gray)
                .onTapGesture { configuration.isOn.toggle() }
            configuration.label
        }
    }
}
