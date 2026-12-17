import SwiftData
import UIKit
import XCTest
@testable import PantryQuest

/// A cookbook far bigger than anyone's: 500 recipes (3 sections x 8 ingredients,
/// 3 tags, 12 steps each) plus one 60-step recipe. Time limits are generous so the
/// simulator never flakes; the `measure` blocks give a baseline to watch.
final class ScaleAndPerformanceTests: XCTestCase {
    private var container: ModelContainer!
    @MainActor private var context: ModelContext { container.mainContext }
    @MainActor private var repository: SwiftDataRecipeRepository { SwiftDataRecipeRepository(context: context) }

    @MainActor override func setUp() async throws {
        container = try PersistenceController.makeContainer(for: .preview)
    }

    override func tearDown() async throws {
        container = nil
    }

    private static let proteins = ["chicken", "beef", "tofu", "salmon", "chickpeas", "pork", "shrimp", "lentils", "egg", "mushroom"]
    private static let dishes = ["Soup", "Curry", "Noodles", "Salad", "Tacos", "Stew", "Rice Bowl", "Pie", "Stir Fry", "Bake"]
    private static let pantry = ["garlic", "onion", "olive oil", "salt", "pepper", "ginger", "soy sauce", "lemon",
                                 "tomato", "basil", "cumin", "butter", "flour", "sugar", "milk", "cilantro",
                                 "carrot", "celery", "paprika", "vinegar", "honey", "rice", "spinach", "crème fraîche"]

    /// Inserts recipes directly (like older stores and the sample seeder), so their search
    /// index starts empty and is built by the same lazy path the Pantry uses.
    @MainActor @discardableResult
    private func seedLargeCookbook(count: Int = 500) throws -> [Recipe] {
        let tags = (0..<12).map { Tag(name: "tag\($0)") }
        tags.forEach { context.insert($0) }
        var recipes: [Recipe] = []
        for n in 0..<count {
            let recipe = Recipe(
                title: "\(Self.proteins[n % 10].capitalized) \(Self.dishes[(n / 10) % 10]) #\(n)",
                summary: "A dependable dinner number \(n).",
                notes: n % 7 == 0 ? "Family favourite, double the sauce" : nil,
                createdAt: Date(timeIntervalSince1970: TimeInterval(1_000_000 + n))
            )
            context.insert(recipe)
            var sections: [IngredientSection] = []
            for s in 0..<3 {
                let section = IngredientSection(title: "Part \(s + 1)", sortIndex: s)
                context.insert(section)
                var lines: [Ingredient] = []
                for i in 0..<8 {
                    let name = s == 0 && i == 0 ? Self.proteins[n % 10] : Self.pantry[(n + s * 8 + i) % Self.pantry.count]
                    let ingredient = Ingredient(quantity: "\(i + 1)", unit: "tbsp", name: name, sortIndex: i)
                    context.insert(ingredient)
                    lines.append(ingredient)
                }
                section.ingredients = lines
                sections.append(section)
            }
            recipe.ingredientSections = sections
            var steps: [InstructionStep] = []
            for i in 0..<12 {
                let step = InstructionStep(text: "Step \(i + 1): simmer and stir for \(i + 2) minutes.", sortIndex: i)
                context.insert(step)
                steps.append(step)
            }
            recipe.steps = steps
            recipe.tags = [tags[n % 12], tags[(n + 1) % 12], tags[(n + 5) % 12]]
            recipes.append(recipe)
        }
        try context.save()
        return recipes
    }

    @MainActor private func photo(width: CGFloat, height: CGFloat, color: UIColor = .orange) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width / 3, height: height / 3))
        }.jpegData(compressionQuality: 0.9)!
    }

    @MainActor private func draft(_ title: String, steps: Int = 1, imageData: Data? = nil) -> RecipeDraft {
        var draft = RecipeDraft()
        draft.title = title
        draft.sections = [IngredientSectionDraft(title: "", ingredients: [IngredientDraft(name: "flour")])]
        draft.steps = (0..<steps).map { StepDraft(text: "Step \($0 + 1)") }
        draft.imageData = imageData
        return draft
    }

    // MARK: Library search at scale

    @MainActor func testFilteringFiveHundredRecipesIsFast() throws {
        let seeded = try seedLargeCookbook()
        XCTAssertTrue(seeded.allSatisfy { $0.searchIndex.isEmpty }, "Directly inserted recipes start without an index")
        XCTAssertEqual(try repository.refreshSearchIndexes(seeded), 500)
        XCTAssertTrue(seeded.allSatisfy(\.hasCurrentSearchIndex))
        XCTAssertEqual(try repository.refreshSearchIndexes(seeded), 0, "Up-to-date indexes aren't rewritten")

        let all = try context.fetch(RecipeQueries.allRecipes)
        XCTAssertEqual(all.count, 500)
        let queries = ["chickpea", "garlic", "soup", "creme fraiche", "tag3", "double sauce", "zzz", "c", "salmon curry"]

        let start = Date()
        var counts: [String: Int] = [:]
        for query in queries {
            counts[query] = RecipeLibraryFilter(searchText: query).apply(to: all).count
        }
        let elapsed = Date().timeIntervalSince(start)
        XCTAssertLessThan(elapsed, 0.5, "\(queries.count) searches over 500 recipes took \(elapsed)s")

        XCTAssertEqual(counts["chickpea"], 50)
        XCTAssertEqual(counts["zzz"], 0)
        XCTAssertEqual(counts["c"], 500)
        XCTAssertEqual(counts["salmon curry"], 5)

        let hits = RecipeLibraryFilter(searchText: "crème FRAÎCHE").apply(to: all)
        XCTAssertFalse(hits.isEmpty)
        XCTAssertEqual(hits.first?.matchNote, "Ingredient: crème fraîche", "Notes come from the index, with original text")

        var filter = RecipeLibraryFilter(searchText: "garlic")
        filter.sort = .alphabetical
        measure {
            _ = filter.apply(to: all)
        }
    }

    @MainActor func testFilterFallsBackForRecipesWithoutIndex() throws {
        let recipes = try seedLargeCookbook(count: 3)
        XCTAssertTrue(recipes[0].searchIndex.isEmpty)
        let results = RecipeLibraryFilter(searchText: "chicken").apply(to: recipes)
        XCTAssertEqual(results.map(\.recipe.title), ["Chicken Soup #0"])
        XCTAssertTrue(recipes[0].searchIndex.isEmpty, "Matching never writes to the model")

        var byTag = RecipeLibraryFilter()
        byTag.tagName = Tag.normalize("tag1")
        XCTAssertEqual(Set(byTag.apply(to: recipes).map(\.recipe.title)), ["Chicken Soup #0", "Beef Soup #1"])
    }

    @MainActor func testSearchIndexFollowsEdits() throws {
        var draft = draft("Plain Toast")
        draft.notes = "Use day-old bread"
        draft.tagNames = ["Breakfast"]
        let saved = try repository.save(draft)
        XCTAssertTrue(saved.hasCurrentSearchIndex)
        XCTAssertEqual(RecipeLibraryFilter.match(["day"], in: saved), "Mentioned in notes")
        XCTAssertEqual(RecipeLibraryFilter.match(["breakfast"], in: saved), "Tag: #Breakfast")
        XCTAssertNil(RecipeLibraryFilter.match(["avocado"], in: saved))

        var edit = RecipeDraft(recipe: saved)
        edit.sections[0].ingredients.append(IngredientDraft(name: "Avocado"))
        edit.notes = "Line one\nline two"
        let resaved = try repository.save(edit)
        XCTAssertEqual(RecipeLibraryFilter.match(["avocado"], in: resaved), "Ingredient: Avocado")
        XCTAssertEqual(RecipeLibraryFilter.match(["two"], in: resaved), "Mentioned in notes", "Newlines in notes don't break the index")
        XCTAssertNil(RecipeLibraryFilter.match(["day"], in: resaved))
    }

    func testSearchIndexFormatRoundTrips() {
        let index = RecipeSearchIndex.build(
            title: "Crème Brûlée", ingredientNames: ["Cream", "Sugar\u{1F}x"],
            tags: [(name: "Dessert", normalizedName: "dessert")], notes: "a\nb", summary: nil
        )
        let fields = RecipeSearchIndex.fields(in: index)
        XCTAssertEqual(fields?.map(\.kind), [.title, .ingredient, .ingredient, .tag, .notes])
        XCTAssertEqual(fields?.first?.folded, "creme brulee")
        XCTAssertEqual(fields?[3].display, "#Dessert")
        XCTAssertTrue(RecipeSearchIndex.containsTag("dessert", in: index))
        XCTAssertFalse(RecipeSearchIndex.containsTag("desser", in: index))
        XCTAssertNil(RecipeSearchIndex.fields(in: "old format"))
        XCTAssertEqual(RecipeLibraryFilter.match(["brulee"], inIndex: index), "")
    }

    // MARK: Sprite covers

    @MainActor func testSpriteCoverPickingColdVersusWarm() throws {
        let recipes = try seedLargeCookbook()
        RecipeArtwork.clearCoverSpriteCache()

        let coldStart = Date()
        let cold = recipes.map(RecipeArtwork.coverSprites(for:))
        let coldTime = Date().timeIntervalSince(coldStart)

        let warmStart = Date()
        let warm = recipes.map(RecipeArtwork.coverSprites(for:))
        let warmTime = Date().timeIntervalSince(warmStart)

        XCTAssertEqual(cold, warm)
        XCTAssertTrue(cold.allSatisfy { !$0.isEmpty })
        XCTAssertLessThan(warmTime, coldTime, "cold \(coldTime)s, warm \(warmTime)s")
        XCTAssertLessThan(warmTime, 0.1, "Warm covers for 500 recipes took \(warmTime)s")
        XCTAssertLessThan(coldTime, 10, "Cold covers for 500 recipes took \(coldTime)s")

        let input = RecipeArtwork.coverInput(for: recipes[4])
        XCTAssertEqual(input.title, "Chickpeas Soup #4")
        XCTAssertEqual(input.ingredients.count, 24)
        XCTAssertEqual(input.ingredients.first, "chickpeas")
        XCTAssertEqual(input.steps.count, 12)
        XCTAssertEqual(input.tags, ["tag4", "tag5", "tag9"])

        // An edit bumps updatedAt, so the next lookup sees the new title.
        recipes[4].title = "Pizza Night"
        recipes[4].updatedAt = .now
        XCTAssertNotEqual(RecipeArtwork.coverSprites(for: recipes[4]), cold[4])

        measure {
            _ = recipes.map(RecipeArtwork.coverSprites(for:))
        }
    }

    /// The keyword index must pick exactly what a substring search per keyword picks.
    func testRuleIndexMatchesSubstringSearch() {
        let texts = [
            "Chicken Noodle Soup", "Kimchi Fried Rice with a fried egg", "Crab Cakes", "Goat Cheese Tart",
            "California Roll", "Shepherd's Pie", "Pigs in a Blanket", "Bread and Butter Pudding",
            "Spaghetti squash with brown butter", "Berries and cream", "Thai green curry", "Peaches",
            "chickpeas tomato onion garlic olive oil", "Beef Stroganoff over egg noodles", "Hot dogs",
        ].map(RecipeSpritePicker.normalize) + ["  rice  bowl ", "rice bowl", " rice bowl", " fried  rice ", "", " "]
        let ruleSets = [
            RecipeSpritePicker.signatureRules,
            RecipeSpritePicker.dishRules + RecipeSpritePicker.ingredientRules + RecipeSpritePicker.stapleRules,
            RecipeSpritePicker.cuisineRules, RecipeSpritePicker.methodRules,
        ]
        for rules in ruleSets {
            let index = RecipeSpritePicker.RuleIndex(rules)
            for text in texts {
                let expected = rules.enumerated().compactMap { offset, rule in
                    RecipeSpritePicker.firstMatch(of: rule.keywords, in: text).map { "\(offset)@\($0.position)+\($0.length)" }
                }
                let actual = index.firstMatches(in: text).map { "\($0.rule)@\($0.position)+\($0.length)" }
                XCTAssertEqual(actual, expected, "“\(text)”")
            }
        }
    }

    func testSpriteWidthAndLayers() {
        let art = SpriteArt(name: "test", rows: ["o.p", "ppo"])
        XCTAssertEqual(art.width, 3)
        XCTAssertTrue(art.isRectangular)
        let layers = SpriteLayers.build(art)
        XCTAssertEqual(layers.count, 2, "One merged path per colour")
        XCTAssertEqual(layers.map(\.path.boundingRect), [CGRect(x: 0, y: 0, width: 3, height: 2), CGRect(x: 0, y: 0, width: 3, height: 2)])
        XCTAssertEqual(SpriteLayers.build(SpriteLibrary.star).isEmpty, false)
    }

    // MARK: Long recipes

    @MainActor func testSixtyStepRecipeRoundTripKeepsOrderAndIDs() throws {
        try seedLargeCookbook(count: 20)
        let saved = try repository.save(draft("Cassoulet, the long way", steps: 60))
        XCTAssertEqual(saved.orderedSteps.count, 60)

        let fetched = try XCTUnwrap(try repository.recipe(withID: saved.id))
        var round = RecipeDraft(recipe: fetched)
        XCTAssertEqual(round.steps.map(\.text), (1...60).map { "Step \($0)" })
        let ids = round.steps.map(\.id)
        XCTAssertEqual(fetched.orderedSteps.map(\.id), ids)

        round.steps.reverse()
        let resaved = try repository.save(round)
        XCTAssertEqual(resaved.orderedSteps.map(\.id), ids.reversed(), "IDs survive a reorder")
        XCTAssertEqual(resaved.orderedSteps.map(\.sortIndex), Array(0..<60))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<InstructionStep>()), 20 * 12 + 60, "No orphaned or duplicated steps")
    }

    // MARK: Photos

    @MainActor func testDownsamplerRejectsNonImagesAndCapsSize() throws {
        XCTAssertNil(ImageDownsampler.jpegData(from: Data("nope".utf8)))
        XCTAssertNil(ImageDownsampler.jpegData(from: Data()))
        let big = photo(width: 3000, height: 2000)

        let shrunk = try XCTUnwrap(ImageDownsampler.jpegData(from: big))
        let image = try XCTUnwrap(UIImage(data: shrunk)?.cgImage)
        XCTAssertEqual(max(image.width, image.height), 1600)
        XCTAssertEqual(image.width, 1600)

        let small = try XCTUnwrap(ImageDownsampler.jpegData(from: photo(width: 400, height: 300)))
        XCTAssertEqual(UIImage(data: small)?.cgImage?.width, 400, "Never upscales")

        XCTAssertNil(PixelArtRenderer.render(Data("nope".utf8)))
    }

    @MainActor func testThumbnailOnSaveAndVersionBumpsOnlyWhenPhotoChanges() throws {
        let first = photo(width: 1600, height: 1200)
        let saved = try repository.save(draft("Peach Galette", imageData: first))
        let thumb = try XCTUnwrap(saved.thumbnailData)
        let thumbImage = try XCTUnwrap(UIImage(data: thumb)?.cgImage)
        XCTAssertEqual(max(thumbImage.width, thumbImage.height), Recipe.thumbnailMaxPixelSize)
        XCTAssertLessThan(thumb.count, first.count)
        XCTAssertEqual(saved.imageVersion, 1)
        XCTAssertTrue(saved.hasPhoto)

        // Editing anything else keeps the photo, thumbnail and version.
        var edit = RecipeDraft(recipe: saved)
        edit.notes = "Brush with jam"
        let unchanged = try repository.save(edit)
        XCTAssertEqual(unchanged.imageVersion, 1)
        XCTAssertEqual(unchanged.thumbnailData, thumb)

        var replace = RecipeDraft(recipe: unchanged)
        replace.imageData = photo(width: 800, height: 800, color: .green)
        let replaced = try repository.save(replace)
        XCTAssertEqual(replaced.imageVersion, 2)
        XCTAssertNotEqual(replaced.thumbnailData, thumb)

        var remove = RecipeDraft(recipe: replaced)
        remove.imageData = nil
        let removed = try repository.save(remove)
        XCTAssertEqual(removed.imageVersion, 3)
        XCTAssertNil(removed.thumbnailData)
        XCTAssertNil(removed.imageData)
        XCTAssertFalse(removed.hasPhoto)

        let plain = try repository.save(draft("No Photo Soup"))
        XCTAssertEqual(plain.imageVersion, 1, "Saved: photo state known (none)")
        XCTAssertFalse(plain.needsPhotoBackfill)
        XCTAssertFalse(plain.hasPhoto)
    }

    @MainActor func testOlderRecipeGetsThumbnailOnce() throws {
        let legacy = Recipe(title: "Old Photo Pie")
        legacy.imageData = photo(width: 1200, height: 900)
        try repository.insert(legacy)
        XCTAssertTrue(legacy.needsPhotoBackfill)
        XCTAssertTrue(legacy.hasPhoto, "Falls back to checking the blob until the thumbnail exists")

        legacy.applyBackfilledThumbnail(legacy.imageData.flatMap(Recipe.makeThumbnail(from:)))
        XCTAssertFalse(legacy.needsPhotoBackfill)
        XCTAssertNotNil(legacy.thumbnailData)
        XCTAssertEqual(legacy.imageVersion, 1)

        let none = Recipe(title: "Old Plain Pie")
        try repository.insert(none)
        none.applyBackfilledThumbnail(nil)
        XCTAssertFalse(none.needsPhotoBackfill)
        XCTAssertFalse(none.hasPhoto, "Known to have no photo without reading the blob")
    }

    func testPixelArtCacheRemembersFailures() {
        let cache = PixelArtCache()
        let id = UUID()
        XCTAssertNil(cache.cached(recipeID: id, imageVersion: 1, grid: .card), "Miss before rendering")
        XCTAssertNil(cache.cover(for: id, imageVersion: 1, imageData: Data("nope".utf8)))
        let remembered = cache.cached(recipeID: id, imageVersion: 1, grid: .card)
        XCTAssertNotNil(remembered, "The failure is cached")
        XCTAssertNil(remembered ?? nil)

        let photos = PhotoCoverCache()
        XCTAssertNil(photos.image(for: id, imageVersion: 1, imageData: Data("nope".utf8), maxPixelSize: 300))
        XCTAssertNotNil(photos.cached(recipeID: id, imageVersion: 1, maxPixelSize: 300))
    }

    // MARK: Migration

    /// A store written by schema 1.0.0 opens with the current schema, keeping its data.
    @MainActor func testSchemaOnePointZeroStoreMigrates() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "pq-migration-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "old.store")

        do {
            let oldSchema = Schema(versionedSchema: PantryQuestSchemaV1_0.self)
            let oldContainer = try ModelContainer(
                for: oldSchema,
                configurations: [ModelConfiguration(schema: oldSchema, url: url, cloudKitDatabase: .none)]
            )
            let old = PantryQuestSchemaV1_0.Recipe(title: "Grandma's Dal")
            old.imageData = Data([1, 2, 3])
            oldContainer.mainContext.insert(old)
            try oldContainer.mainContext.save()
        }

        let schema = PersistenceController.schema
        let container = try ModelContainer(
            for: schema,
            migrationPlan: PantryQuestMigrationPlan.self,
            configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)]
        )
        let recipes = try container.mainContext.fetch(FetchDescriptor<Recipe>())
        XCTAssertEqual(recipes.map(\.title), ["Grandma's Dal"])
        let recipe = try XCTUnwrap(recipes.first)
        XCTAssertEqual(recipe.imageVersion, 0)
        XCTAssertNil(recipe.thumbnailData)
        XCTAssertEqual(recipe.searchIndex, "")
        XCTAssertTrue(recipe.needsPhotoBackfill)
        XCTAssertEqual(RecipeLibraryFilter(searchText: "dal").apply(to: recipes).count, 1)
    }
}
