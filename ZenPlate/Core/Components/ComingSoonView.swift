import SwiftUI

struct ComingSoonView: View {
    let title: String
    let icon: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(AppColor.primaryBlue.opacity(0.5))
            Text(title)
                .font(.title2.bold())
                .foregroundColor(AppColor.textMain)
            Text("Скоро тут зʼявиться функціонал")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding()
    }
}
