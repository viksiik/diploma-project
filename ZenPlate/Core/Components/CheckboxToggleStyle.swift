import SwiftUI

struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                .foregroundColor(configuration.isOn ? AppColor.primaryBlue : .gray)
                .onTapGesture { configuration.isOn.toggle() }
            configuration.label
        }
    }
}
