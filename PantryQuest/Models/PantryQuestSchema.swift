import Foundation
import SwiftData

/// Version 1 of the on-disk schema. Add `PantryQuestSchemaV2` plus a migration
/// stage here when a model changes shape.
enum PantryQuestSchemaV1: VersionedSchema {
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
}

enum PantryQuestMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [PantryQuestSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}
