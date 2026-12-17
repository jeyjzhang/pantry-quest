import Foundation
import SwiftData

/// Cooking-mode progress: one session per recipe, saved on every change so an
/// interrupted cook (call, app closed, phone died) picks up where it stopped.
extension SwiftDataRecipeRepository {
    func cookingSession(for recipe: Recipe) throws -> CookingSession {
        let timestamp = now()
        if let session = recipe.cookingSession {
            if session.completedAt != nil {
                // The last cook finished: this is a fresh one.
                session.completedAt = nil
                session.currentStepIndex = 0
                session.checkedIngredientIDs = []
                session.updatedAt = timestamp
            } else {
                // The recipe may have been edited since: keep progress inside what still exists.
                session.currentStepIndex = Self.clampedStep(session.currentStepIndex, in: recipe)
                session.checkedIngredientIDs = session.checkedIngredientIDs.intersection(Self.ingredientIDs(of: recipe))
            }
            try saveOrRollback()
            return session
        }
        let session = CookingSession(createdAt: timestamp)
        context.insert(session)
        session.recipe = recipe
        recipe.cookingSession = session
        try saveOrRollback()
        return session
    }

    func saveCookingProgress(_ session: CookingSession, stepIndex: Int, checkedIngredientIDs: Set<UUID>) throws {
        guard let recipe = session.recipe else { return }
        let step = Self.clampedStep(stepIndex, in: recipe)
        let checks = checkedIngredientIDs.intersection(Self.ingredientIDs(of: recipe))
        guard step != session.currentStepIndex || checks != session.checkedIngredientIDs else { return }
        session.currentStepIndex = step
        session.checkedIngredientIDs = checks
        session.updatedAt = now()
        try saveOrRollback()
    }

    func finishCooking(_ session: CookingSession, markAsCooked: Bool) throws {
        let timestamp = now()
        session.completedAt = timestamp
        session.updatedAt = timestamp
        if markAsCooked, let recipe = session.recipe {
            recipe.lastCookedAt = timestamp
            // "Regular Rotation" already implies cooked; don't demote it.
            if recipe.status == .wantToTry { recipe.status = .cooked }
            recipe.updatedAt = timestamp
        }
        try saveOrRollback()
    }

    func discardCookingProgress(for recipe: Recipe) throws {
        guard let session = recipe.cookingSession else { return }
        recipe.cookingSession = nil
        context.delete(session)
        try saveOrRollback()
    }

    private static func clampedStep(_ index: Int, in recipe: Recipe) -> Int {
        let count = recipe.steps?.count ?? 0
        return min(max(index, 0), max(count - 1, 0))
    }

    private static func ingredientIDs(of recipe: Recipe) -> Set<UUID> {
        Set((recipe.ingredientSections ?? []).flatMap { ($0.ingredients ?? []).map(\.id) })
    }
}

extension Recipe {
    /// Unfinished cooking progress worth offering to resume, or nil.
    var resumableCookingSession: CookingSession? {
        guard let session = cookingSession, session.completedAt == nil,
              session.currentStepIndex > 0 || !session.checkedIngredientIDsRaw.isEmpty
        else { return nil }
        return session
    }
}
