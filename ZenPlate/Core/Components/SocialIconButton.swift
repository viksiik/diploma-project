import SwiftUI

struct SocialIconButton: View {
    let icon: String
    var body: some View {
        Image(systemName: icon)
            .font(.title3)
            .foregroundColor(AppColor.primaryBlue)
            .frame(width: 42, height: 42)
            .background(Circle().stroke(Color.gray.opacity(0.2)))
    }
}
