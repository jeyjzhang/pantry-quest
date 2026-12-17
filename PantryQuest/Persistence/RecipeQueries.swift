import Foundation
import SwiftData

/// The one place fetch descriptors are defined, shared by `@Query` in views
/// and by `RecipeRepository` implementations.
enum RecipeQueries {
    static func recent(limit: Int = 12) -> FetchDescriptor<Recipe> {
        var descriptor = FetchDescriptor<Recipe>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return descriptor
    }

    static var favorites: FetchDescriptor<Recipe> {
        FetchDescriptor<Recipe>(
            predicate: #Predicate { $0.isFavorite == true },
            sortBy: [SortDescriptor(\.title)]
        )
    }

    static var allRecipes: FetchDescriptor<Recipe> {
        FetchDescriptor<Recipe>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
    }

    static var collections: FetchDescriptor<RecipeCollection> {
        FetchDescriptor<RecipeCollection>(
            sortBy: [SortDescriptor(\.sortIndex), SortDescriptor(\.name)]
        )
    }
}
