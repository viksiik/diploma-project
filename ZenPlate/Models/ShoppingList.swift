import Foundation
import FirebaseFirestore

struct ShoppingList: Codable {
    @DocumentID var id: String?
    var weekStart: Date
    var items: [ShoppingItem]
    var lastGeneratedAt: Date?

    static func empty(weekStart: Date) -> ShoppingList {
        ShoppingList(
            id: ShoppingListService.weekKey(weekStart),
            weekStart: weekStart,
            items: [],
            lastGeneratedAt: nil
        )
    }
}
