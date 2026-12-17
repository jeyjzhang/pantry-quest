import SwiftData
import XCTest
@testable import PantryQuest

final class LibraryAndShelvesTests: XCTestCase {
    private var container: ModelContainer!

    @MainActor override func setUp() async throws {
        container = try PersistenceController.makeContainer(for: .preview)
    }

    override func tearDown() async throws {
        container = nil
    }

    @MainActor private func repository() -> SwiftDataRecipeRepository {
        SwiftDataRecipeRepository(context: container.mainContext)
    }

    @MainActor @discardableResult
    private func recipe(_ title: String, ingredients: [String] = ["salt"], tags: [String] = [], notes: String = "",
                        status: RecipeStatus = .wantToTry, favorite: Bool = false, shelves: [UUID] = [],
                        createdAt: Date? = nil, cookedAt: Date? = nil) throws -> Recipe {
        var draft = RecipeDraft()
        draft.title = title
        draft.sections = [IngredientSectionDraft(title: "", ingredients: ingredients.map { IngredientDraft(name: $0) })]
        draft.steps = [StepDraft(text: "Cook it.")]
        draft.tagNames = tags
        draft.notes = notes
        draft.status = status
        draft.isFavorite = favorite
        draft.collectionIDs = shelves
        let saved = try repository().save(draft)
        if let createdAt { saved.createdAt = createdAt }
        saved.lastCookedAt = cookedAt
        return saved
    }

    // MARK: Search

    @MainActor func testSearchMatchesTitleIngredientTagAndNotes() throws {
        try recipe("Chana Masala", ingredients: ["chickpeas", "tomato"])
        try recipe("Hummus Plate", ingredients: ["Chickpeas", "tahini"], tags: ["snack"])
        try recipe("Lemon Bars", ingredients: ["lemon"], notes: "Great with crème fraîche")
        let all = try container.mainContext.fetch(RecipeQueries.allRecipes)

        let chickpea = RecipeLibraryFilter(searchText: "chickpea").apply(to: all)
        XCTAssertEqual(Set(chickpea.map(\.recipe.title)), ["Chana Masala", "Hummus Plate"])
        XCTAssertEqual(chickpea.first { $0.recipe.title == "Hummus Plate" }?.matchNote, "Ingredient: Chickpeas")

        XCTAssertEqual(RecipeLibraryFilter(searchText: "#SNACK").apply(to: all).map(\.recipe.title), ["Hummus Plate"])
        let accent = RecipeLibraryFilter(searchText: "creme").apply(to: all)
        XCTAssertEqual(accent.map(\.recipe.title), ["Lemon Bars"], "Accents are ignored")
        XCTAssertEqual(accent.first?.matchNote, "Mentioned in notes")

        let titleHit = RecipeLibraryFilter(searchText: "masala").apply(to: all)
        XCTAssertNil(titleHit.first?.matchNote, "A title match needs no explanation")
    }

    @MainActor func testEveryWordMustMatchSomewhere() throws {
        try recipe("Tomato Soup", ingredients: ["tomato", "basil"])
        try recipe("Tomato Salad", ingredients: ["tomato", "cucumber"])
        let all = try container.mainContext.fetch(RecipeQueries.allRecipes)
        XCTAssertEqual(RecipeLibraryFilter(searchText: "tomato basil").apply(to: all).map(\.recipe.title), ["Tomato Soup"])
        XCTAssertTrue(RecipeLibraryFilter(searchText: "tomato mango").apply(to: all).isEmpty)
        XCTAssertEqual(RecipeLibraryFilter(searchText: "   ").apply(to: all).count, 2, "Blank search shows everything")
    }

    // MARK: Filters

    @MainActor func testFiltersCombine() throws {
        let weeknight = try repository().createCollection(named: "Weeknight", colorToken: "moss", iconToken: "pot")
        try recipe("A", tags: ["quick"], status: .cooked, favorite: true, shelves: [weeknight.id])
        try recipe("B", tags: ["quick"], status: .cooked, favorite: false, shelves: [weeknight.id])
        try recipe("C", tags: ["slow"], status: .wantToTry, favorite: true)
        let all = try container.mainContext.fetch(RecipeQueries.allRecipes)

        var filter = RecipeLibraryFilter()
        filter.shelfID = weeknight.id
        XCTAssertEqual(Set(filter.apply(to: all).map(\.recipe.title)), ["A", "B"])
        filter.favoritesOnly = true
        XCTAssertEqual(filter.apply(to: all).map(\.recipe.title), ["A"])
        XCTAssertEqual(filter.activeFilterCount, 2)

        filter.clearFilters()
        filter.tagName = Tag.normalize("Quick")
        filter.status = .cooked
        XCTAssertEqual(Set(filter.apply(to: all).map(\.recipe.title)), ["A", "B"])
        filter.status = .wantToTry
        XCTAssertTrue(filter.apply(to: all).isEmpty)
        XCTAssertTrue(filter.isFiltering)
    }

    // MARK: Sorting

    @MainActor func testSorts() throws {
        let base = Date(timeIntervalSince1970: 1_000_000)
        try recipe("banana bread", createdAt: base, cookedAt: base.addingTimeInterval(50))
        try recipe("Apple Pie", createdAt: base.addingTimeInterval(10))
        try recipe("Carrot Cake", createdAt: base.addingTimeInterval(20), cookedAt: base.addingTimeInterval(90))
        try recipe("Date Squares", createdAt: base.addingTimeInterval(5))
        let all = try container.mainContext.fetch(RecipeQueries.allRecipes)

        func titles(_ sort: LibrarySort) -> [String] {
            RecipeLibraryFilter(sort: sort).apply(to: all).map(\.recipe.title)
        }
        XCTAssertEqual(titles(.recent), ["Carrot Cake", "Apple Pie", "Date Squares", "banana bread"])
        XCTAssertEqual(titles(.alphabetical), ["Apple Pie", "banana bread", "Carrot Cake", "Date Squares"], "Case-insensitive")
        XCTAssertEqual(titles(.recentlyCooked), ["Carrot Cake", "banana bread", "Apple Pie", "Date Squares"],
                       "Cooked first, newest first; then never-cooked A to Z")
    }

    // MARK: Shelves

    @MainActor func testEditShelfValidatesName() throws {
        let repo = repository()
        let one = try repo.createCollection(named: "Bakes", colorToken: "moss", iconToken: "pot")
        try repo.createCollection(named: "Soups", colorToken: "moss", iconToken: "pot")

        try repo.update(one, name: "  Bake Sale ", colorToken: "berry", iconToken: "bread")
        XCTAssertEqual(one.name, "Bake Sale")
        XCTAssertEqual(one.colorToken, "berry")
        XCTAssertEqual(one.iconToken, "bread")

        XCTAssertThrowsError(try repo.update(one, name: "soups", colorToken: "moss", iconToken: "pot"), "Names stay unique")
        XCTAssertThrowsError(try repo.update(one, name: "  ", colorToken: "moss", iconToken: "pot"))
        XCTAssertNoThrow(try repo.update(one, name: "Bake Sale", colorToken: "gold", iconToken: "pot"), "Keeping its own name is fine")
    }

    @MainActor func testReorderShelves() throws {
        let repo = repository()
        let a = try repo.createCollection(named: "A", colorToken: "moss", iconToken: "pot")
        let b = try repo.createCollection(named: "B", colorToken: "moss", iconToken: "pot")
        let c = try repo.createCollection(named: "C", colorToken: "moss", iconToken: "pot")
        try repo.reorderCollections([c, a, b])
        let fetched = try container.mainContext.fetch(RecipeQueries.collections)
        XCTAssertEqual(fetched.map(\.name), ["C", "A", "B"])
        XCTAssertEqual(fetched.map(\.sortIndex), [0, 1, 2])

        let d = try repo.createCollection(named: "D", colorToken: "moss", iconToken: "pot")
        XCTAssertEqual(d.sortIndex, 3, "New shelves go at the end")
    }

    @MainActor func testSetRecipesOnShelfKeepsRemovedRecipes() throws {
        let repo = repository()
        let shelf = try repo.createCollection(named: "Picnic", colorToken: "moss", iconToken: "pot")
        let one = try recipe("One", shelves: [shelf.id])
        let two = try recipe("Two")
        let three = try recipe("Three")

        try repo.setRecipes([two, three], on: shelf)
        XCTAssertEqual(Set(shelf.recipes?.map(\.title) ?? []), ["Two", "Three"])
        XCTAssertTrue(one.collections?.isEmpty ?? true)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<Recipe>()), 3, "Taking a recipe off a shelf never deletes it")

        try repo.setRecipes([], on: shelf)
        XCTAssertEqual(shelf.recipeCount, 0)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<Recipe>()), 3)
    }

    @MainActor func testDeletingShelfKeepsRecipesAndUpdatesFilterChoices() throws {
        let repo = repository()
        let shelf = try repo.createCollection(named: "Gone Soon", colorToken: "moss", iconToken: "pot")
        try recipe("Stays", shelves: [shelf.id])
        XCTAssertEqual(ShelfCopy.deleteMessage(for: shelf), "Its 1 recipe stays in your cookbook. Only the shelf is removed.")
        try repo.delete(shelf)
        let recipes = try container.mainContext.fetch(RecipeQueries.allRecipes)
        XCTAssertEqual(recipes.map(\.title), ["Stays"])
        XCTAssertTrue(recipes[0].collections?.isEmpty ?? true)
    }
}
