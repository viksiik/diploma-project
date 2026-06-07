import SwiftUI

struct WelcomeView: View {
    var body: some View {
        ZStack {
            AuthBackgroundView()
            
            VStack {
                Spacer()
                
                VStack(spacing: 15) {
                    Text(L.t("auth.welcomeTitle"))
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)

                    Text(L.t("auth.welcomeSubtitle"))
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                Spacer()
                
                VStack(spacing: 24) {
                    
                    NavigationLink(destination: SignInView()) {
                        Text(L.t("auth.signIn"))
                            .foregroundColor(AppColor.primaryBlue)
                            .bold()
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .foregroundColor(AppColor.primaryBlue)
                    .cornerRadius(AppRadius.large)

                    NavigationLink(destination: RegisterView()) {
                        Text(L.t("auth.signUp"))
                            .foregroundColor(AppColor.primaryBlue)
                            .bold()
                    }
                    
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(AppRadius.large)
                    
                    
                }
                
                .cornerRadius(AppRadius.large)
                .padding(.horizontal, AppPadding.large)
                .padding(.bottom, AppPadding.large)
                
                
            }
        }
    }
}

