import Foundation
import SwiftData

/// A frozen copy of the models as they shipped in schema 1.0.0 (Phase 6.6), so
/// SwiftData can recognise stores written by that version and migrate them.
///
/// Never edit these types: their shape must match what is already on disk.
/// Entity names come from the class names, so they line up with the live models.
enum PantryQuestSchemaV1_0: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }

    static var models: [any PersistentModel.Type] {
        [
            Recipe.self,
            SourceReference.self,
            IngredientSection.self,
            Ingredient.self,
            InstructionStep.self,
            RecipeCollection.self,
            Tag.self,
            CookingSession.self,
        ]
    }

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
        var servings: String?
        var notes: String?
        var statusRaw: String = "wantToTry"
        var isFavorite: Bool = false
        var lastCookedAt: Date?
        var originalImportText: String?
        var isSampleData: Bool = false

        @Relationship(deleteRule: .cascade, inverse: \SourceReference.recipe)
        var source: SourceReference?

        @Relationship(deleteRule: .cascade, inverse: \IngredientSection.recipe)
        var ingredientSections: [IngredientSection]? = []

        @Relationship(deleteRule: .cascade, inverse: \InstructionStep.recipe)
        var steps: [InstructionStep]? = []

        @Relationship(deleteRule: .cascade, inverse: \CookingSession.recipe)
        var cookingSession: CookingSession?

        @Relationship(deleteRule: .nullify, inverse: \RecipeCollection.recipes)
        var collections: [RecipeCollection]? = []

        @Relationship(deleteRule: .nullify, inverse: \Tag.recipes)
        var tags: [Tag]? = []

        init(title: String) { self.title = title }
    }

    @Model
    final class SourceReference {
        var id: UUID = UUID()
        var createdAt: Date = Date()
        var updatedAt: Date = Date()
        var urlString: String?
        var normalizedURL: String?
        var sourceName: String?
        var creatorName: String?
        var platformRaw: String = "manual"
        var importStatusRaw: String = "notAttempted"
        var lastCheckedAt: Date?

        var recipe: Recipe?

        init() {}
    }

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

        init() {}
    }

    @Model
    final class Ingredient {
        var id: UUID = UUID()
        var createdAt: Date = Date()
        var updatedAt: Date = Date()
        var sortIndex: Int = 0
        var quantity: String?
        var unit: String?
        var name: String = ""
        var note: String?
        var isUncertain: Bool = false

        var section: IngredientSection?

        init() {}
    }

    @Model
    final class InstructionStep {
        var id: UUID = UUID()
        var createdAt: Date = Date()
        var updatedAt: Date = Date()
        var sortIndex: Int = 0
        var text: String = ""
        var isUncertain: Bool = false

        var recipe: Recipe?

        init() {}
    }

    @Model
    final class RecipeCollection {
        var id: UUID = UUID()
        var createdAt: Date = Date()
        var updatedAt: Date = Date()
        var name: String = ""
        var colorToken: String = "moss"
        var iconToken: String = "pot"
        var sortIndex: Int = 0

        @Relationship(deleteRule: .nullify)
        var recipes: [Recipe]? = []

        init() {}
    }

    @Model
    final class Tag {
        var id: UUID = UUID()
        var createdAt: Date = Date()
        var updatedAt: Date = Date()
        var name: String = ""
        var normalizedName: String = ""

        @Relationship(deleteRule: .nullify)
        var recipes: [Recipe]? = []

        init() {}
    }

    @Model
    final class CookingSession {
        var id: UUID = UUID()
        var createdAt: Date = Date()
        var updatedAt: Date = Date()
        var currentStepIndex: Int = 0
        var checkedIngredientIDsRaw: String = ""
        var completedAt: Date?

        var recipe: Recipe?

        init() {}
    }
}
