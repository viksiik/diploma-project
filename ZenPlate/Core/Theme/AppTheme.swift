import SwiftUI
import Combine

enum AppColor {
    static let primaryBlue = Color("PrimaryBlue")
    static let background = Color("AppBackground")
    static let cardBackground = Color("CardWhite")
    static let textMain = Color("TextMain")
    static let textSecondary = Color("TextSecondary")
    static let darkBlue = Color("DarkBlue")
}

enum AppFont {
    static let body: Font = .body
    static let title: Font = .title
}

enum AppPadding {
    static let small: CGFloat = 8
    static let medium: CGFloat = 16
    static let large: CGFloat = 24
}

enum AppRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 16
    static let large: CGFloat = 24
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AppColor.cardBackground)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

extension View {
    func appCardStyle() -> some View {
        self.modifier(CardModifier())
    }
}

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return L.t("theme.system")
        case .light:  return L.t("theme.light")
        case .dark:   return L.t("theme.dark")
        }
    }
    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light:  return "sun.max.fill"
        case .dark:   return "moon.fill"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case uk, en
    var id: String { rawValue }

    var title: String {
        switch self {
        case .uk: return "Українська"
        case .en: return "English"
        }
    }
    var flag: String {
        switch self {
        case .uk: return "🇺🇦"
        case .en: return "🇬🇧"
        }
    }
    var locale: Locale { Locale(identifier: rawValue) }
}

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private enum Keys {
        static let theme    = "app.theme"
        static let language = "app.language"
        static let rememberMe = "app.rememberMe"
    }

    @Published var theme: AppTheme {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: Keys.theme) }
    }

    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: Keys.language) }
    }

    @Published var rememberMe: Bool {
        didSet { UserDefaults.standard.set(rememberMe, forKey: Keys.rememberMe) }
    }

    private init() {
        let themeRaw = UserDefaults.standard.string(forKey: Keys.theme) ?? AppTheme.system.rawValue
        self.theme = AppTheme(rawValue: themeRaw) ?? .system

        let langRaw = UserDefaults.standard.string(forKey: Keys.language) ?? AppLanguage.uk.rawValue
        self.language = AppLanguage(rawValue: langRaw) ?? .uk

        let hasKey = UserDefaults.standard.object(forKey: Keys.rememberMe) != nil
        self.rememberMe = hasKey ? UserDefaults.standard.bool(forKey: Keys.rememberMe) : true
    }
}

