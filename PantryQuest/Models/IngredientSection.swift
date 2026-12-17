import Foundation
import SwiftData

/// A titled group of ingredients, e.g. "For the dough". A nil title is the main list.
@Model
final class IngredientSection {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var title: String?
    var sortIndex: Int = 0

    var recipe: Recipe?

    @Relationship(deleteRule: .cascade, inverse: \Ingredient.section)
    var ingredients: [Ingredient]? = []

    init(id: UUID = UUID(), title: String? = nil, sortIndex: Int, createdAt: Date = .now) {
        self.id = id
        self.title = title
        self.sortIndex = sortIndex
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}

extension IngredientSection {
    var orderedIngredients: [Ingredient] {
        (ingredients ?? []).sorted { $0.sortIndex < $1.sortIndex }
    }

    /// The section title with surrounding whitespace removed, or nil when it is blank.
    var displayTitle: String? {
        guard let trimmed = title?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }
}
