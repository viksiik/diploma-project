import SwiftUI

struct RegisterView: View {
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var iAgree = false
    @State private var didAttemptSubmit = false

    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    private var nameError: String? {
        guard didAttemptSubmit else { return nil }
        return name.trimmingCharacters(in: .whitespaces).isEmpty
            ? L.t("validation.nameRequired") : nil
    }

    private var emailError: String? {
        guard didAttemptSubmit else { return nil }
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return L.t("validation.emailRequired") }
        let emailRegex = #"^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        if trimmed.range(of: emailRegex, options: .regularExpression) == nil {
            return L.t("validation.emailInvalid")
        }
        return nil
    }

    private var passwordError: String? {
        guard didAttemptSubmit else { return nil }
        if password.isEmpty { return L.t("validation.passwordRequired") }
        if password.count < 8 { return L.t("validation.passwordTooShort") }
        if !password.contains(where: { $0.isUppercase }) { return L.t("validation.passwordNoUppercase") }
        if !password.contains(where: { $0.isNumber }) { return L.t("validation.passwordNoDigit") }
        return nil
    }

    private var isFormValid: Bool {
        nameError == nil && emailError == nil && passwordError == nil &&
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        password.count >= 8 &&
        password.contains(where: { $0.isUppercase }) &&
        password.contains(where: { $0.isNumber })
    }

    var body: some View {
        ZStack {
            AuthBackgroundView()

            VStack(spacing: 0) {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.top, 10).padding(.horizontal, 25)

                Spacer()

                VStack(spacing: 22) {
                    Text(L.t("auth.getStarted"))
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(AppColor.primaryBlue)

                    VStack(spacing: 18) {
                        VStack(alignment: .leading, spacing: 4) {
                            CustomTextField(
                                title: L.t("auth.fullName"),
                                text: $name,
                                placeholder: L.t("auth.enterFullName"),
                                icon: "person",
                                autocapitalization: .words
                            )
                            if let err = nameError {
                                AuthErrorLabel(text: err)
                            }
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            CustomTextField(
                                title: L.t("common.email"),
                                text: $email,
                                placeholder: L.t("auth.enterEmail"),
                                icon: "envelope",
                                keyboardType: .emailAddress,
                                autocapitalization: .never
                            )
                            if let err = emailError {
                                AuthErrorLabel(text: err)
                            }
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            CustomTextField(
                                title: L.t("common.password"),
                                text: $password,
                                placeholder: L.t("auth.enterPassword"),
                                icon: "lock",
                                isSecure: true
                            )
                            if let err = passwordError {
                                AuthErrorLabel(text: err)
                            } else if !password.isEmpty {
                                PasswordStrengthView(password: password)
                            }
                        }
                    }

                    Toggle(isOn: $iAgree) {
                        Text(L.t("auth.iAgree"))
                            .font(.footnote).foregroundColor(.gray)
                    }
                    .toggleStyle(CheckboxToggleStyle())

                    MainButton(title: authManager.isLoading ? L.t("auth.loading") : L.t("auth.signUp")) {
                        didAttemptSubmit = true
                        guard isFormValid else { return }
                        authManager.signUp(email: email, password: password, name: name)
                    }
                    .disabled(!iAgree || authManager.isLoading)
                    .opacity(iAgree ? 1 : 0.5)

                    if !authManager.errorMessage.isEmpty {
                        AuthErrorBanner(message: authManager.errorMessage)
                    }

                    HStack {
                        Text(L.t("auth.hasAccount")).foregroundColor(.gray)
                        Button(L.t("auth.signIn")) { dismiss() }
                            .foregroundColor(AppColor.primaryBlue).bold()
                    }
                    .font(.footnote).padding(.bottom, 20)
                }
                .padding(30)
                .background(Color(UIColor.systemBackground))
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 40, topTrailingRadius: 40))
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .onChange(of: authManager.isAuthenticated) { _ in
            authManager.errorMessage = ""
        }
    }
}

// MARK: - Shared Auth Error Components

struct AuthErrorLabel: View {
    let text: String
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "exclamationmark.circle")
                .font(.caption)
            Text(text)
                .font(.caption)
        }
        .foregroundColor(.red)
        .padding(.leading, 4)
    }
}

struct AuthErrorBanner: View {
    let message: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.footnote)
            Text(message)
                .font(.footnote)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .foregroundColor(Color(red: 0.8, green: 0.1, blue: 0.1))
        .padding(10)
        .background(Color.red.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Password Strength Indicator

private struct PasswordStrengthView: View {
    let password: String

    private var strength: (level: Int, label: String, color: Color) {
        var score = 0
        if password.count >= 8 { score += 1 }
        if password.contains(where: { $0.isUppercase }) { score += 1 }
        if password.contains(where: { $0.isNumber }) { score += 1 }
        if password.count >= 12 { score += 1 }
        switch score {
        case 4:    return (4, "Надійний", .green)
        case 3:    return (3, "Добрий", Color(red: 0.4, green: 0.75, blue: 0.2))
        case 2:    return (2, "Середній", .orange)
        default:   return (1, "Слабкий", .red)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                ForEach(1...4, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(i <= strength.level ? strength.color : Color.gray.opacity(0.25))
                        .frame(height: 4)
                }
            }
            Text(strength.label)
                .font(.caption2)
                .foregroundColor(strength.color)
        }
        .padding(.horizontal, 4)
        .animation(.easeInOut(duration: 0.2), value: strength.level)
    }
}

#Preview {
    RegisterView()
        .environmentObject(AuthManager())
}
