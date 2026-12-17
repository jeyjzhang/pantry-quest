#if DEBUG
import SwiftData
import SwiftUI

/// In-memory containers for SwiftUI previews.
@MainActor
enum PreviewContainer {
    /// Seeded with `SampleData`.
    static let shared: ModelContainer = {
        do {
            let container = try PersistenceController.makeContainer(for: .preview)
            try SampleData.seed(into: container.mainContext)
            return container
        } catch {
            fatalError("Preview container failed: \(error)")
        }
    }()

    /// Empty, for previewing empty states.
    static var empty: ModelContainer {
        do {
            return try PersistenceController.makeContainer(for: .preview)
        } catch {
            fatalError("Preview container failed: \(error)")
        }
    }

    static func recipe(titled title: String) -> Recipe {
        let descriptor = FetchDescriptor<Recipe>(predicate: #Predicate { $0.title == title })
        guard let recipe = try? shared.mainContext.fetch(descriptor).first else {
            fatalError("No sample recipe titled \(title)")
        }
        return recipe
    }

    static func collection(named name: String) -> RecipeCollection {
        let descriptor = FetchDescriptor<RecipeCollection>(predicate: #Predicate { $0.name == name })
        guard let collection = try? shared.mainContext.fetch(descriptor).first else {
            fatalError("No sample collection named \(name)")
        }
        return collection
    }
}
#endif
