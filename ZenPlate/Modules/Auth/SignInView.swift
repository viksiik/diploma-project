import SwiftUI

struct SignInView: View {
    @State private var email = ""
    @State private var password = ""
    @ObservedObject private var settings = AppSettings.shared

    @State private var showResetConfirm = false
    @State private var showResetSuccess = false
    @State private var showResetEmailEmpty = false

    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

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
                .padding(.top, 10)
                .padding(.horizontal, 25)

                Spacer()

                VStack(spacing: 25) {
                    Text(L.t("auth.welcomeBack"))
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(AppColor.primaryBlue)

                    VStack(spacing: 20) {
                        CustomTextField(
                            title: L.t("common.email"),
                            text: $email,
                            placeholder: L.t("auth.enterEmail"),
                            icon: "envelope",
                            keyboardType: .emailAddress,
                            autocapitalization: .never
                        )
                        CustomTextField(
                            title: L.t("common.password"),
                            text: $password,
                            placeholder: L.t("auth.enterPassword"),
                            icon: "lock",
                            isSecure: true
                        )
                    }

                    HStack {
                        Toggle(isOn: $settings.rememberMe) {
                            Text(L.t("auth.rememberMe"))
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                        .toggleStyle(CheckboxToggleStyle())

                        Spacer()

                        Button(L.t("auth.forgotPassword")) {
                            if email.trimmingCharacters(in: .whitespaces).isEmpty {
                                showResetEmailEmpty = true
                            } else {
                                showResetConfirm = true
                            }
                        }
                        .font(.footnote.bold())
                        .foregroundColor(AppColor.primaryBlue)
                    }

                    MainButton(
                        title: authManager.isLoading ? L.t("auth.loading") : L.t("auth.signIn")
                    ) {
                        authManager.signIn(email: email, password: password)
                    }

                    if !authManager.errorMessage.isEmpty {
                        AuthErrorBanner(message: authManager.errorMessage)
                    }

                    HStack {
                        Text(L.t("auth.noAccount")).foregroundColor(.gray)
                        NavigationLink(destination: RegisterView()) {
                            Text(L.t("auth.signUp"))
                                .foregroundColor(AppColor.primaryBlue)
                                .bold()
                        }
                    }.font(.footnote)
                }
                .padding(30)
                .background(Color(UIColor.systemBackground))
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 40, topTrailingRadius: 40))
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .onChange(of: email) { _ in authManager.errorMessage = "" }
        .onChange(of: password) { _ in authManager.errorMessage = "" }

        .alert(L.t("auth.resetTitle"), isPresented: $showResetConfirm) {
            Button(L.t("auth.send")) {
                Task {
                    let ok = await authManager.resetPassword(email: email)
                    if ok { showResetSuccess = true }
                }
            }
            Button(L.t("common.cancel"), role: .cancel) { }
        } message: {
            Text(L.t("auth.resetPrompt", email))
        }

        .alert(L.t("auth.resetSent"), isPresented: $showResetSuccess) {
            Button(L.t("common.ok")) { }
        } message: {
            Text(L.t("auth.resetSentMessage"))
        }

        .alert(L.t("auth.resetTitle"), isPresented: $showResetEmailEmpty) {
            Button(L.t("common.ok")) { }
        } message: {
            Text(L.t("auth.resetEnterEmail"))
        }
    }


}

#Preview {
    SignInView()
        .environmentObject(AuthManager())
}
