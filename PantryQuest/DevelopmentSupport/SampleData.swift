#if DEBUG
import Foundation
import SwiftData

/// Development-only sample cookbook. Compiled out of Release builds, written
/// only to the separate sample store or to in-memory preview stores, and every
/// record is flagged `isSampleData`. All recipes are original and the source
/// links point at example.com, never at real posts.
@MainActor
enum SampleData {
    /// Seeds the context if it holds no recipes yet.
    static func seedIfNeeded(_ context: ModelContext) throws {
        let existing = try context.fetchCount(FetchDescriptor<Recipe>())
        guard existing == 0 else { return }
        try seed(into: context)
    }

    static func seed(into context: ModelContext, now: Date = .now) throws {
        let shelves: [String: RecipeCollection] = Dictionary(uniqueKeysWithValues: [
            RecipeCollection(name: "Weeknight Dinners", colorToken: "moss", iconToken: "pot", sortIndex: 0, createdAt: now),
            RecipeCollection(name: "Bake Sale", colorToken: "pumpkin", iconToken: "bread", sortIndex: 1, createdAt: now),
            RecipeCollection(name: "Cozy Weekend", colorToken: "berry", iconToken: "mushroom", sortIndex: 2, createdAt: now),
            RecipeCollection(name: "Someday Projects", colorToken: "gold", iconToken: "jar", sortIndex: 3, createdAt: now),
        ].map { ($0.name, $0) })
        shelves.values.forEach { context.insert($0) }

        var tags: [String: Tag] = [:]
        func tag(_ name: String) -> Tag {
            if let existing = tags[name] { return existing }
            let created = Tag(name: name, createdAt: now)
            context.insert(created)
            tags[name] = created
            return created
        }

        for (offset, spec) in specs.enumerated() {
            let created = Calendar.current.date(byAdding: .day, value: -spec.daysAgo, to: now) ?? now
            let recipe = Recipe(
                title: spec.title,
                summary: spec.summary,
                prepMinutes: spec.prep,
                cookMinutes: spec.cook,
                servings: spec.servings,
                notes: spec.notes,
                status: spec.status,
                isFavorite: spec.favorite,
                createdAt: created.addingTimeInterval(TimeInterval(offset))
            )
            recipe.isSampleData = true
            recipe.originalImportText = spec.originalText
            if let days = spec.lastCookedDaysAgo {
                recipe.lastCookedAt = Calendar.current.date(byAdding: .day, value: -days, to: now)
            }
            context.insert(recipe)

            if let source = spec.source {
                let reference = SourceReference(
                    url: source.url.flatMap(URL.init(string:)),
                    sourceName: source.name,
                    creatorName: source.creator,
                    platform: source.platform,
                    importStatus: source.status,
                    createdAt: created
                )
                context.insert(reference)
                recipe.source = reference
            }

            var sections: [IngredientSection] = []
            for (sectionIndex, sectionSpec) in spec.sections.enumerated() {
                let section = IngredientSection(title: sectionSpec.title, sortIndex: sectionIndex, createdAt: created)
                context.insert(section)
                var ingredients: [Ingredient] = []
                for (index, line) in sectionSpec.lines.enumerated() {
                    let ingredient = Ingredient(
                        quantity: line.quantity,
                        unit: line.unit,
                        name: line.name,
                        note: line.note,
                        isUncertain: line.uncertain,
                        sortIndex: index,
                        createdAt: created
                    )
                    context.insert(ingredient)
                    ingredients.append(ingredient)
                }
                section.ingredients = ingredients
                sections.append(section)
            }
            recipe.ingredientSections = sections

            var steps: [InstructionStep] = []
            for (index, step) in spec.steps.enumerated() {
                let instruction = InstructionStep(text: step.text, isUncertain: step.uncertain, sortIndex: index, createdAt: created)
                context.insert(instruction)
                steps.append(instruction)
            }
            recipe.steps = steps

            recipe.collections = spec.shelves.compactMap { shelves[$0] }
            recipe.tags = spec.tags.map(tag)
        }

        try context.save()
    }

    // MARK: - Specs

    struct Line {
        var quantity: String?
        var unit: String?
        var name: String
        var note: String?
        var uncertain = false
    }

    struct SectionSpec {
        var title: String?
        var lines: [Line]
    }

    struct StepSpec {
        var text: String
        var uncertain = false
    }

    struct SourceSpec {
        var platform: SourcePlatform
        var url: String?
        var name: String?
        var creator: String?
        var status: ImportStatus
    }

    struct RecipeSpec {
        var title: String
        var summary: String?
        var prep: Int?
        var cook: Int?
        var servings: String?
        var status: RecipeStatus
        var favorite = false
        var notes: String?
        var tags: [String] = []
        var shelves: [String] = []
        var source: SourceSpec?
        var sections: [SectionSpec]
        var steps: [StepSpec]
        var daysAgo: Int
        var lastCookedDaysAgo: Int?
        var originalText: String?
    }

    private static func line(_ quantity: String?, _ unit: String?, _ name: String, note: String? = nil, uncertain: Bool = false) -> Line {
        Line(quantity: quantity, unit: unit, name: name, note: note, uncertain: uncertain)
    }

    private static func steps(_ texts: String...) -> [StepSpec] {
        texts.map { StepSpec(text: $0) }
    }

    static let specs: [RecipeSpec] = [
        RecipeSpec(
            title: "Brown Butter Miso Noodles",
            summary: "Nutty, salty, ten-minute noodles for nights when the fridge is bare.",
            prep: 5, cook: 10, servings: "2",
            status: .regularRotation, favorite: true,
            notes: "Add a soft egg if there's one around. Chili crisp on top is non-negotiable.",
            tags: ["weeknight", "noodles", "quick"],
            shelves: ["Weeknight Dinners"],
            source: SourceSpec(platform: .instagram, url: "https://example.com/sample/brown-butter-miso-noodles", name: "Instagram", creator: "@cozy.stovetop (sample)", status: .partial),
            sections: [SectionSpec(title: nil, lines: [
                line("200", "g", "dried udon or ramen noodles"),
                line("3", "tbsp", "unsalted butter"),
                line("1½", "tbsp", "white miso"),
                line("1", "tsp", "soy sauce"),
                line("2", nil, "scallions", note: "thinly sliced"),
                line(nil, nil, "chili crisp", note: "to serve"),
            ])],
            steps: steps(
                "Bring a pot of water to a boil and cook the noodles until just tender. Save a mug of the cooking water, then drain.",
                "Meanwhile, melt the butter in a wide pan over medium heat. Keep swirling until it smells nutty and the solids turn golden brown.",
                "Take the pan off the heat and whisk in the miso and soy sauce with a splash of noodle water until glossy.",
                "Toss the noodles in the sauce, adding more water a spoonful at a time until every strand is coated.",
                "Top with scallions and chili crisp. Eat immediately."
            ),
            daysAgo: 1, lastCookedDaysAgo: 3
        ),
        RecipeSpec(
            title: "Grandma-Style Apple Hand Pies",
            summary: "Flaky little pies with a cinnamon apple filling and a crackly glaze.",
            prep: 45, cook: 25, servings: "10 pies",
            status: .cooked, favorite: true,
            notes: "Chill the shaped pies for 15 minutes before baking — they hold their crimp much better.",
            tags: ["baking", "autumn", "make-ahead"],
            shelves: ["Bake Sale", "Cozy Weekend"],
            source: SourceSpec(platform: .website, url: "https://example.com/sample/apple-hand-pies?utm_source=share", name: "Example Kitchen Journal", creator: "Example Kitchen", status: .succeeded),
            sections: [
                SectionSpec(title: "For the dough", lines: [
                    line("2½", "cups", "all-purpose flour"),
                    line("1", "tsp", "fine salt"),
                    line("1", "tbsp", "sugar"),
                    line("1", "cup", "cold unsalted butter", note: "cubed"),
                    line("6–8", "tbsp", "ice water"),
                ]),
                SectionSpec(title: "For the filling", lines: [
                    line("3", nil, "tart apples", note: "peeled and diced small"),
                    line("⅓", "cup", "brown sugar"),
                    line("1", "tsp", "cinnamon"),
                    line("1", "tbsp", "lemon juice"),
                    line("1", "tbsp", "cornstarch"),
                ]),
                SectionSpec(title: "For the glaze", lines: [
                    line("1", "cup", "powdered sugar"),
                    line("2", "tbsp", "milk"),
                    line("½", "tsp", "vanilla extract"),
                ]),
            ],
            steps: steps(
                "Whisk the flour, salt and sugar. Rub in the butter until it looks like coarse crumbs with some pea-sized pieces.",
                "Drizzle in ice water a tablespoon at a time, tossing until the dough just holds together. Pat into two discs, wrap, and chill for 1 hour.",
                "Simmer the apples, brown sugar, cinnamon and lemon juice for 6–8 minutes. Stir in the cornstarch and cook 1 minute more. Cool completely.",
                "Heat the oven to 200°C / 400°F. Roll the dough 3 mm thick and cut 10 cm rounds.",
                "Spoon filling onto half of each round, fold, and crimp with a fork. Cut a small vent in each.",
                "Bake 22–25 minutes until deep golden. Cool on a rack.",
                "Whisk the glaze ingredients and drizzle over the warm pies."
            ),
            daysAgo: 4, lastCookedDaysAgo: 10
        ),
        RecipeSpec(
            title: "Sheet-Pan Harvest Vegetables",
            summary: "Whatever's in the crisper, roasted until caramelised.",
            prep: 15, cook: 35, servings: "4",
            status: .wantToTry,
            tags: ["weeknight", "vegetarian"],
            shelves: ["Weeknight Dinners"],
            source: SourceSpec(platform: .manual, url: nil, name: nil, creator: nil, status: .notAttempted),
            sections: [SectionSpec(title: nil, lines: [
                line("1", nil, "small squash", note: "cubed"),
                line("3", nil, "carrots", note: "cut into batons"),
                line("1", nil, "red onion", note: "in wedges"),
                line(nil, nil, "olive oil"),
                line(nil, nil, "salt and pepper", note: "to taste"),
                line("1", "tsp", "smoked paprika"),
            ])],
            steps: steps(
                "Heat the oven to 220°C / 425°F.",
                "Toss everything on a large sheet pan with enough olive oil to coat. Spread out so nothing is crowded.",
                "Roast 30–35 minutes, flipping once, until browned at the edges."
            ),
            daysAgo: 7
        ),
        RecipeSpec(
            title: "Pantry Lentil Soup",
            summary: "A thrifty, cumin-scented soup built from shelf staples.",
            prep: 10, cook: 40, servings: "4–6",
            status: .regularRotation,
            notes: "Freezes beautifully. Squeeze in lemon right before serving.",
            tags: ["soup", "budget", "freezer-friendly"],
            shelves: ["Cozy Weekend", "Weeknight Dinners"],
            source: SourceSpec(platform: .pastedText, url: nil, name: "Pasted caption", creator: "@lentil.club (sample)", status: .partial),
            sections: [SectionSpec(title: nil, lines: [
                line("1", "cup", "red lentils", note: "rinsed"),
                line("1", nil, "onion", note: "diced"),
                line("2", "cloves", "garlic"),
                line("1", "tsp", "ground cumin"),
                line("1", "can", "chopped tomatoes", uncertain: true),
                line("5", "cups", "stock or water", uncertain: true),
                line(nil, nil, "lemon", note: "to finish"),
            ])],
            steps: [
                StepSpec(text: "Soften the onion in a little oil for 8 minutes. Add the garlic and cumin and cook 1 minute."),
                StepSpec(text: "Add the lentils, tomatoes and stock. Simmer 25–30 minutes until the lentils collapse.", uncertain: true),
                StepSpec(text: "Blend partly for a creamy texture, season well, and finish with lemon."),
            ],
            daysAgo: 12, lastCookedDaysAgo: 20,
            originalText: """
            PANTRY LENTIL SOUP 🍋 my go-to when payday is far away
            1 cup red lentils, rinsed
            1 onion diced, 2 cloves garlic, 1 tsp cumin
            1 can tomatoes + about 5 cups stock
            Soften onion ~8 min, add garlic + cumin. In go lentils, tomatoes, stock. Simmer 25-30 till it collapses. Blend half, season, LEMON.
            #soup #budget
            """
        ),
        RecipeSpec(
            title: "Overnight Oats, Three Ways",
            summary: "One base, three moods: berry, peanut-banana, and carrot cake.",
            prep: 5, cook: nil, servings: "1 jar",
            status: .wantToTry,
            tags: ["breakfast", "make-ahead"],
            shelves: [],
            source: nil,
            sections: [
                SectionSpec(title: "Base", lines: [
                    line("½", "cup", "rolled oats"),
                    line("½", "cup", "milk of choice"),
                    line("¼", "cup", "yogurt"),
                    line("1", "tsp", "chia seeds"),
                ]),
                SectionSpec(title: "Toppings (pick one)", lines: [
                    line("1", "handful", "berries"),
                    line("1", "tbsp", "peanut butter", note: "with sliced banana"),
                    line("2", "tbsp", "grated carrot", note: "plus cinnamon and raisins"),
                ]),
            ],
            steps: steps(
                "Stir the base ingredients together in a jar.",
                "Add your chosen topping, cover, and refrigerate overnight.",
                "Loosen with a splash of milk in the morning."
            ),
            daysAgo: 20
        ),
        RecipeSpec(
            title: "Slow Sunday Ragù",
            summary: "A deliberately long, low-and-slow sauce for a day at home. A good test of very long recipes.",
            prep: 30, cook: 210, servings: "8",
            status: .cooked,
            notes: "Make a double batch and freeze half in flat bags.",
            tags: ["sunday", "pasta", "project"],
            shelves: ["Cozy Weekend", "Someday Projects"],
            source: SourceSpec(platform: .website, url: "https://example.com/sample/slow-sunday-ragu", name: "Example Family Recipes", creator: nil, status: .failed),
            sections: [
                SectionSpec(title: "Soffritto", lines: [
                    line("2", "tbsp", "olive oil"),
                    line("1", nil, "onion", note: "finely diced"),
                    line("2", nil, "carrots", note: "finely diced"),
                    line("2", "stalks", "celery", note: "finely diced"),
                ]),
                SectionSpec(title: "Ragù", lines: [
                    line("500", "g", "beef mince"),
                    line("500", "g", "pork mince"),
                    line("2", "tbsp", "tomato paste"),
                    line("1", "cup", "dry white wine"),
                    line("1", "cup", "whole milk"),
                    line("800", "g", "canned whole tomatoes"),
                    line("2", "cups", "stock"),
                    line("1", nil, "parmesan rind", note: "optional"),
                    line(nil, nil, "nutmeg", note: "a grating"),
                ]),
                SectionSpec(title: "To serve", lines: [
                    line("600", "g", "fresh pappardelle"),
                    line(nil, nil, "grated parmesan"),
                ]),
            ],
            steps: steps(
                "Warm the olive oil in a heavy pot over medium-low heat.",
                "Add the onion, carrot and celery with a pinch of salt. Cook gently for 15 minutes until very soft but not browned.",
                "Raise the heat to medium-high. Add the beef and pork in batches, breaking them up, until no pink remains.",
                "Keep cooking until the meat sizzles and starts to brown, about 10 minutes more.",
                "Stir in the tomato paste and cook for 2 minutes.",
                "Pour in the wine and simmer until it has almost completely evaporated.",
                "Add the milk and a grating of nutmeg. Simmer until the milk is absorbed, about 10 minutes.",
                "Crush in the tomatoes by hand, then add the stock and parmesan rind.",
                "Bring to a bare simmer, partly cover, and cook for 3 hours, stirring every 20–30 minutes.",
                "Add a splash of water whenever it looks thick or starts to catch.",
                "Remove the rind. Taste and adjust the seasoning.",
                "Cook the pappardelle in well-salted water until just shy of done.",
                "Toss the pasta with a few ladles of ragù and a splash of pasta water until glossy.",
                "Serve with plenty of parmesan."
            ),
            daysAgo: 30, lastCookedDaysAgo: 14
        ),
    ]
}
#endif
