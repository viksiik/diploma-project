
import Foundation

enum AppTab: Hashable, CaseIterable {
    case home, plan, list, myRecipes

    var icon: String {
        switch self {
        case .home:      return "house.fill"
        case .plan:      return "calendar"
        case .list:      return "checklist"
        case .myRecipes: return "book.closed.fill"
        }
    }

    var title: String {
        switch self {
        case .home:      return L.t("tab.home")
        case .plan:      return L.t("tab.plan")
        case .list:      return L.t("tab.list")
        case .myRecipes: return L.t("tab.myRecipes")
        }
    }
}
