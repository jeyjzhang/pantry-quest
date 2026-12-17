import Foundation
import SwiftData

/// A single recipe in the cookbook.
///
/// CloudKit-ready: every stored property has a default or is optional,
/// every relationship is optional, and nothing is marked unique.
@Model
final class Recipe {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    var title: String = ""
    var summary: String?
    @Attribute(.externalStorage) var imageData: Data?
    var prepMinutes: Int?
    var cookMinutes: Int?
    /// Free text so ranges like "4–6" or "1 loaf" are preserved exactly.
    var servings: String?
    var notes: String?
    var statusRaw: String = "wantToTry"
    var isFavorite: Bool = false
    var lastCookedAt: Date?
    /// The raw text a recipe was parsed from, kept so the user can recover from a bad parse.
    var originalImportText: String?
    /// True only for records created by the development sample seeder.
    var isSampleData: Bool = false

    @Relationship(deleteRule: .cascade, inverse: \SourceReference.recipe)
    var source: SourceReference?

    @Relationship(deleteRule: .cascade, inverse: \IngredientSection.recipe)
    var ingredientSections: [IngredientSection]? = []

    @Relationship(deleteRule: .cascade, inverse: \InstructionStep.recipe)
    var steps: [InstructionStep]? = []

    @Relationship(deleteRule: .cascade, inverse: \CookingSession.recipe)
    var cookingSession: CookingSession?

    /// Deleting a recipe only removes it from its collections.
    @Relationship(deleteRule: .nullify, inverse: \RecipeCollection.recipes)
    var collections: [RecipeCollection]? = []

    @Relationship(deleteRule: .nullify, inverse: \Tag.recipes)
    var tags: [Tag]? = []

    init(
        id: UUID = UUID(),
        title: String,
        summary: String? = nil,
        prepMinutes: Int? = nil,
        cookMinutes: Int? = nil,
        servings: String? = nil,
        notes: String? = nil,
        status: RecipeStatus = .wantToTry,
        isFavorite: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.prepMinutes = prepMinutes
        self.cookMinutes = cookMinutes
        self.servings = servings
        self.notes = notes
        self.statusRaw = status.rawValue
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}

extension Recipe {
    var status: RecipeStatus {
        get { RecipeStatus(rawValue: statusRaw) ?? .wantToTry }
        set { statusRaw = newValue.rawValue }
    }

    var orderedSections: [IngredientSection] {
        (ingredientSections ?? []).sorted { $0.sortIndex < $1.sortIndex }
    }

    var orderedSteps: [InstructionStep] {
        (steps ?? []).sorted { $0.sortIndex < $1.sortIndex }
    }

    var sortedTags: [Tag] {
        (tags ?? []).sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var sortedCollections: [RecipeCollection] {
        (collections ?? []).sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var ingredientCount: Int {
        (ingredientSections ?? []).reduce(0) { $0 + ($1.ingredients?.count ?? 0) }
    }

    /// Total of prep and cook time, or nil when neither is known.
    var totalMinutes: Int? {
        switch (prepMinutes, cookMinutes) {
        case (nil, nil): nil
        default: (prepMinutes ?? 0) + (cookMinutes ?? 0)
        }
    }

    var hasUncertainContent: Bool {
        orderedSteps.contains(where: \.isUncertain)
            || orderedSections.contains { $0.orderedIngredients.contains(where: \.isUncertain) }
    }
}
