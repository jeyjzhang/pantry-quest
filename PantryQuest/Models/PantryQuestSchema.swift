import Foundation
import SwiftData

/// The current on-disk schema (1.1.0), built from the live model classes.
///
/// 1.1.0 added `Recipe.thumbnailData`, `Recipe.imageVersion` and `Recipe.searchIndex`
/// (all optional or defaulted, so the change is lightweight and CloudKit-safe).
/// The name stays `V1` because `PersistenceController` refers to it; the frozen
/// 1.0.0 shape lives in `PantryQuestSchemaV1_0`.
///
/// To change a model again: freeze the current models into a new `PantryQuestSchemaV1_1`
/// copy, bump `versionIdentifier` here, and add a stage below.
enum PantryQuestSchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 1, 0) }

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
}

enum PantryQuestMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [PantryQuestSchemaV1_0.self, PantryQuestSchemaV1.self]
    }

    static var stages: [MigrationStage] {
        [
            // New properties only; existing recipes get their thumbnail and search
            // index lazily (see `Recipe+Derived`).
            .lightweight(fromVersion: PantryQuestSchemaV1_0.self, toVersion: PantryQuestSchemaV1.self),
        ]
    }
}
