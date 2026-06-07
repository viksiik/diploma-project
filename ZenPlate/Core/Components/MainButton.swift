import SwiftUI

struct MainButton: View {
    let title: String
    var backgroundColor: Color = AppColor.primaryBlue
    var foregroundColor: Color = .white
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(foregroundColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(backgroundColor)
                .cornerRadius(AppRadius.large)
                .shadow(color: backgroundColor.opacity(0.3), radius: 10, x: 0, y: 5)
        }
    }
}
