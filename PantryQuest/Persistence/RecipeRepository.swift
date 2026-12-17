import Foundation
import SwiftData
import SwiftUI

/// All writes and business rules for recipes and collections.
///
/// Views read live data with `@Query(RecipeQueries...)` and send every change
/// through this protocol, so rules (timestamps, uniqueness, deletion
/// semantics) live in one testable place and a sync-aware implementation can
/// replace the local one later.
@MainActor
protocol RecipeRepository {
    func recentRecipes(limit: Int) throws -> [Recipe]
    func favoriteRecipes() throws -> [Recipe]
    func allCollections() throws -> [RecipeCollection]
    /// Finds a saved recipe whose source URL is equivalent to `url` (tracking parameters ignored).
    func recipe(matchingSourceURL url: URL) throws -> Recipe?

    func allTags() throws -> [Tag]
    func recipe(withID id: UUID) throws -> Recipe?

    /// Creates or updates the recipe described by `draft` and returns it.
    /// Child rows keep their IDs; rows removed from the draft are deleted.
    @discardableResult
    func save(_ draft: RecipeDraft) throws -> Recipe

    func insert(_ recipe: Recipe) throws
    func setFavorite(_ isFavorite: Bool, for recipe: Recipe) throws
    func delete(_ recipe: Recipe) throws

    /// The recipe's cooking session: the unfinished one, or a fresh start after a finished cook.
    func cookingSession(for recipe: Recipe) throws -> CookingSession
    /// Saves the current step and ingredient checks (clamped to what the recipe still has).
    func saveCookingProgress(_ session: CookingSession, stepIndex: Int, checkedIngredientIDs: Set<UUID>) throws
    /// Ends the cook. Marking it cooked sets `lastCookedAt` and moves "Want to Try" to "Cooked".
    func finishCooking(_ session: CookingSession, markAsCooked: Bool) throws
    /// Forgets unfinished progress so the next cook starts at step 1.
    func discardCookingProgress(for recipe: Recipe) throws

    @discardableResult
    func createCollection(named name: String, colorToken: String, iconToken: String) throws -> RecipeCollection
    func rename(_ collection: RecipeCollection, to name: String) throws
    /// Changes a shelf's name, color and icon together (the name is validated like `rename`).
    func update(_ collection: RecipeCollection, name: String, colorToken: String, iconToken: String) throws
    /// Saves a new shelf order: `ordered` gets sort indexes 0, 1, 2…
    func reorderCollections(_ ordered: [RecipeCollection]) throws
    /// Makes exactly `recipes` sit on the shelf. Recipes taken off are not deleted.
    func setRecipes(_ recipes: [Recipe], on collection: RecipeCollection) throws
    /// Removes the collection only. Its recipes stay in the cookbook.
    func delete(_ collection: RecipeCollection) throws
}

enum RepositoryError: LocalizedError, Equatable {
    case emptyName
    case duplicateCollectionName(String)
    case invalidDraft([DraftIssue])

    var errorDescription: String? {
        switch self {
        case .emptyName:
            "Please give it a name."
        case .duplicateCollectionName(let name):
            "You already have a shelf called “\(name)”."
        case .invalidDraft(let issues):
            issues.first?.message ?? "Please check the recipe and try again."
        }
    }
}

// MARK: - Environment injection

private struct RecipeRepositoryFactoryKey: EnvironmentKey {
    static let defaultValue: @MainActor (ModelContext) -> any RecipeRepository = { context in
        SwiftDataRecipeRepository(context: context)
    }
}

extension EnvironmentValues {
    /// Builds the repository for the current model context. Override in tests or previews.
    var recipeRepositoryFactory: @MainActor (ModelContext) -> any RecipeRepository {
        get { self[RecipeRepositoryFactoryKey.self] }
        set { self[RecipeRepositoryFactoryKey.self] = newValue }
    }
}
