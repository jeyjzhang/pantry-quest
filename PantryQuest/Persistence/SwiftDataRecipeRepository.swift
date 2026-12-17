import Foundation
import SwiftData

/// Local SwiftData implementation of `RecipeRepository`.
@MainActor
struct SwiftDataRecipeRepository: RecipeRepository {
    let context: ModelContext
    var now: () -> Date = { Date() }

    // MARK: Reads

    func recentRecipes(limit: Int) throws -> [Recipe] {
        try context.fetch(RecipeQueries.recent(limit: limit))
    }

    func favoriteRecipes() throws -> [Recipe] {
        try context.fetch(RecipeQueries.favorites)
    }

    func allCollections() throws -> [RecipeCollection] {
        try context.fetch(RecipeQueries.collections)
    }

    func recipe(matchingSourceURL url: URL) throws -> Recipe? {
        guard let key = URLNormalizer.normalizedKey(for: url) else { return nil }
        let optionalKey: String? = key
        // Query the child entity directly: predicates through optional
        // to-one relationships are unreliable on iOS 17.
        let descriptor = FetchDescriptor<SourceReference>(
            predicate: #Predicate { $0.normalizedURL == optionalKey }
        )
        return try context.fetch(descriptor).lazy.compactMap(\.recipe).first
    }

    // MARK: Recipes

    func insert(_ recipe: Recipe) throws {
        // The search index is built lazily: callers often attach ingredients after inserting.
        context.insert(recipe)
        recipe.updatedAt = now()
        try saveOrRollback()
    }

    func setFavorite(_ isFavorite: Bool, for recipe: Recipe) throws {
        guard recipe.isFavorite != isFavorite else { return }
        recipe.isFavorite = isFavorite
        recipe.updatedAt = now()
        try saveOrRollback()
    }

    func delete(_ recipe: Recipe) throws {
        // The model's cascade rules describe intent, but SwiftData on iOS 17
        // does not reliably cascade, so owned children are deleted explicitly.
        for section in recipe.ingredientSections ?? [] {
            for ingredient in section.ingredients ?? [] {
                context.delete(ingredient)
            }
            context.delete(section)
        }
        for step in recipe.steps ?? [] {
            context.delete(step)
        }
        if let source = recipe.source {
            context.delete(source)
        }
        if let session = recipe.cookingSession {
            context.delete(session)
        }
        recipe.collections = []
        recipe.tags = []
        context.delete(recipe)
        try saveOrRollback()
    }

    // MARK: Collections

    @discardableResult
    func createCollection(named name: String, colorToken: String, iconToken: String) throws -> RecipeCollection {
        let trimmed = try validatedCollectionName(name, excluding: nil)
        let nextIndex = (try allCollections().map(\.sortIndex).max() ?? -1) + 1
        let collection = RecipeCollection(
            name: trimmed,
            colorToken: colorToken,
            iconToken: iconToken,
            sortIndex: nextIndex,
            createdAt: now()
        )
        context.insert(collection)
        try saveOrRollback()
        return collection
    }

    func rename(_ collection: RecipeCollection, to name: String) throws {
        let trimmed = try validatedCollectionName(name, excluding: collection)
        collection.name = trimmed
        collection.updatedAt = now()
        try saveOrRollback()
    }

    func update(_ collection: RecipeCollection, name: String, colorToken: String, iconToken: String) throws {
        let trimmed = try validatedCollectionName(name, excluding: collection)
        collection.name = trimmed
        collection.colorToken = colorToken
        collection.iconToken = iconToken
        collection.updatedAt = now()
        try saveOrRollback()
    }

    func reorderCollections(_ ordered: [RecipeCollection]) throws {
        let timestamp = now()
        for (index, collection) in ordered.enumerated() where collection.sortIndex != index {
            collection.sortIndex = index
            collection.updatedAt = timestamp
        }
        try saveOrRollback()
    }

    func setRecipes(_ recipes: [Recipe], on collection: RecipeCollection) throws {
        let timestamp = now()
        let wanted = Set(recipes.map(\.id))
        let current = collection.recipes ?? []
        let currentIDs = Set(current.map(\.id))
        guard wanted != currentIDs else { return }
        // Touch only recipes whose membership actually changed.
        for recipe in current where !wanted.contains(recipe.id) { recipe.updatedAt = timestamp }
        for recipe in recipes where !currentIDs.contains(recipe.id) { recipe.updatedAt = timestamp }
        collection.recipes = recipes
        collection.updatedAt = timestamp
        try saveOrRollback()
    }

    func delete(_ collection: RecipeCollection) throws {
        let timestamp = now()
        let members = collection.recipes ?? []
        // Detach explicitly so the rule is obvious and holds even if the
        // relationship's delete rule is ever changed by mistake.
        collection.recipes = []
        for recipe in members {
            recipe.updatedAt = timestamp
        }
        context.delete(collection)
        try saveOrRollback()
    }

    // MARK: Helpers

    /// Saves, or on failure throws away every unsaved change so the context never
    /// keeps half-applied edits that a later, unrelated save would write.
    func saveOrRollback() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    /// Builds missing or stale search indexes and photo-state markers for older
    /// recipes, then saves once. Doesn't touch `updatedAt`: this isn't an edit.
    /// Thumbnails for older photos are made lazily by `RecipeArtwork` instead, off the main thread.
    @discardableResult
    func refreshSearchIndexes(_ recipes: [Recipe]) throws -> Int {
        var changed = 0
        for recipe in recipes where !recipe.isDeleted && !recipe.hasCurrentSearchIndex {
            if recipe.refreshSearchIndex() { changed += 1 }
        }
        if changed > 0 { try saveOrRollback() }
        return changed
    }

    private func validatedCollectionName(_ name: String, excluding: RecipeCollection?) throws -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw RepositoryError.emptyName }
        let clash = try allCollections().contains { existing in
            existing.persistentModelID != excluding?.persistentModelID
                && existing.name.compare(trimmed, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
        if clash { throw RepositoryError.duplicateCollectionName(trimmed) }
        return trimmed
    }
}
