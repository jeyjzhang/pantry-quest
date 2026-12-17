import Foundation
import SwiftData

/// A user-made cookbook shelf. Named `RecipeCollection` to avoid clashing with `Swift.Collection`.
@Model
final class RecipeCollection {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var name: String = ""
    /// Design-system accent name (see `PQAccent`). Stored as text so the palette can grow.
    var colorToken: String = "moss"
    /// Sprite name (see `SpriteLibrary.named(_:)`).
    var iconToken: String = "pot"
    var sortIndex: Int = 0

    /// Deleting a collection nullifies this side: recipes are never deleted with their shelf.
    @Relationship(deleteRule: .nullify)
    var recipes: [Recipe]? = []

    init(
        id: UUID = UUID(),
        name: String,
        colorToken: String = "moss",
        iconToken: String = "pot",
        sortIndex: Int,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.colorToken = colorToken
        self.iconToken = iconToken
        self.sortIndex = sortIndex
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}

extension RecipeCollection {
    var recipeCount: Int { recipes?.count ?? 0 }

    var recipesByTitle: [Recipe] {
        (recipes ?? []).sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}
