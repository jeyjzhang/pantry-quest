import SwiftData
import XCTest
@testable import PantryQuest

final class RepositoryTests: XCTestCase {
    private var container: ModelContainer!
    @MainActor private var context: ModelContext { container.mainContext }
    private var repository: SwiftDataRecipeRepository!

    @MainActor override func setUp() async throws {
        container = try PersistenceController.makeContainer(for: .preview)
        repository = SwiftDataRecipeRepository(context: container.mainContext)
    }

    @MainActor override func tearDown() async throws {
        repository = nil
        container = nil
    }

    @MainActor private func makeRecipe(_ title: String) throws -> Recipe {
        let recipe = Recipe(title: title)
        try repository.insert(recipe)
        let section = IngredientSection(sortIndex: 0)
        context.insert(section)
        let ingredient = Ingredient(quantity: "1", unit: "cup", name: "flour", sortIndex: 0)
        context.insert(ingredient)
        section.ingredients = [ingredient]
        recipe.ingredientSections = [section]
        let step = InstructionStep(text: "Mix.", sortIndex: 0)
        context.insert(step)
        recipe.steps = [step]
        let source = SourceReference(url: URL(string: "https://example.com/r/\(title)"), platform: .website)
        context.insert(source)
        recipe.source = source
        let session = CookingSession(currentStepIndex: 0)
        context.insert(session)
        recipe.cookingSession = session
        try context.save()
        return recipe
    }

    @MainActor func testDeletingCollectionKeepsItsRecipes() throws {
        let soup = try makeRecipe("Soup")
        let bread = try makeRecipe("Bread")
        let shelf = try repository.createCollection(named: "Cozy", colorToken: "berry", iconToken: "pot")
        soup.collections = [shelf]
        bread.collections = [shelf]
        try context.save()
        XCTAssertEqual(shelf.recipeCount, 2)

        try repository.delete(shelf)

        XCTAssertEqual(try context.fetchCount(FetchDescriptor<RecipeCollection>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Recipe>()), 2)
        XCTAssertEqual(soup.collections?.count ?? 0, 0)
    }

    @MainActor func testDeletingRecipeCascadesChildrenButKeepsCollectionsAndTags() throws {
        let recipe = try makeRecipe("Stew")
        let shelf = try repository.createCollection(named: "Winter", colorToken: "moss", iconToken: "pot")
        let tag = Tag(name: "Hearty")
        context.insert(tag)
        recipe.collections = [shelf]
        recipe.tags = [tag]
        try context.save()

        try repository.delete(recipe)

        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Recipe>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<IngredientSection>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Ingredient>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<InstructionStep>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SourceReference>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CookingSession>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<RecipeCollection>()), 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Tag>()), 1)
    }

    @MainActor func testRecipeCanSitOnMultipleCollections() throws {
        let recipe = try makeRecipe("Pie")
        let a = try repository.createCollection(named: "Bake Sale", colorToken: "pumpkin", iconToken: "bread")
        let b = try repository.createCollection(named: "Autumn", colorToken: "gold", iconToken: "jar")
        recipe.collections = [a, b]
        try context.save()
        XCTAssertEqual(a.recipeCount, 1)
        XCTAssertEqual(b.recipeCount, 1)
        XCTAssertEqual(recipe.sortedCollections.map(\.name), ["Autumn", "Bake Sale"])
    }

    @MainActor func testCollectionNamesAreValidatedAndOrdered() throws {
        XCTAssertThrowsError(try repository.createCollection(named: "   ", colorToken: "moss", iconToken: "pot")) {
            XCTAssertEqual($0 as? RepositoryError, .emptyName)
        }
        let first = try repository.createCollection(named: " Weeknight ", colorToken: "moss", iconToken: "pot")
        XCTAssertEqual(first.name, "Weeknight")
        XCTAssertThrowsError(try repository.createCollection(named: "weeknight", colorToken: "moss", iconToken: "pot"))
        let second = try repository.createCollection(named: "Desserts", colorToken: "berry", iconToken: "pot")
        XCTAssertEqual(second.sortIndex, first.sortIndex + 1)

        try repository.rename(second, to: "Sweets")
        XCTAssertEqual(second.name, "Sweets")
        XCTAssertThrowsError(try repository.rename(second, to: "WEEKNIGHT"))
        XCTAssertNoThrow(try repository.rename(first, to: "Weeknight"))
    }

    @MainActor func testSetFavoriteUpdatesTimestampAndFavoritesQuery() throws {
        let recipe = try makeRecipe("Noodles")
        let later = Date().addingTimeInterval(120)
        let timedRepository = SwiftDataRecipeRepository(context: context, now: { later })

        try timedRepository.setFavorite(true, for: recipe)

        XCTAssertTrue(recipe.isFavorite)
        XCTAssertEqual(recipe.updatedAt, later)
        XCTAssertEqual(try repository.favoriteRecipes().map(\.title), ["Noodles"])
    }

    @MainActor func testRecentRecipesAreNewestFirst() throws {
        for (index, title) in ["Old", "Middle", "New"].enumerated() {
            let recipe = Recipe(title: title, createdAt: Date(timeIntervalSince1970: TimeInterval(index * 1000)))
            context.insert(recipe)
        }
        try context.save()
        XCTAssertEqual(try repository.recentRecipes(limit: 2).map(\.title), ["New", "Middle"])
    }

    @MainActor func testDuplicateSourceLookupIgnoresTrackingParameters() throws {
        let recipe = Recipe(title: "Hand Pies")
        try repository.insert(recipe)
        let source = SourceReference(url: URL(string: "https://www.instagram.com/reel/ABC123/?igsh=xyz"), platform: .instagram)
        context.insert(source)
        recipe.source = source
        try context.save()

        let match = try repository.recipe(matchingSourceURL: XCTUnwrap(URL(string: "https://instagram.com/p/ABC123")))
        XCTAssertEqual(match?.title, "Hand Pies")
        XCTAssertNil(try repository.recipe(matchingSourceURL: XCTUnwrap(URL(string: "https://instagram.com/p/OTHER"))))
    }

    @MainActor func testOrderedChildrenFollowSortIndex() throws {
        let recipe = Recipe(title: "Ordered")
        try repository.insert(recipe)
        let steps = [2, 0, 1].map { InstructionStep(text: "Step \($0)", sortIndex: $0) }
        steps.forEach { context.insert($0) }
        recipe.steps = steps
        try context.save()
        XCTAssertEqual(recipe.orderedSteps.map(\.text), ["Step 0", "Step 1", "Step 2"])
    }

    @MainActor func testSampleDataSeedsOnceAndIsFlagged() throws {
        try SampleData.seedIfNeeded(context)
        let firstCount = try context.fetchCount(FetchDescriptor<Recipe>())
        XCTAssertEqual(firstCount, SampleData.specs.count)
        try SampleData.seedIfNeeded(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Recipe>()), firstCount)
        XCTAssertTrue(try context.fetch(FetchDescriptor<Recipe>()).allSatisfy(\.isSampleData))
    }

    @MainActor func testCookingSessionRoundTripsCheckedIngredients() {
        let session = CookingSession()
        let ids: Set<UUID> = [UUID(), UUID()]
        session.checkedIngredientIDs = ids
        XCTAssertEqual(session.checkedIngredientIDs, ids)
    }
}
