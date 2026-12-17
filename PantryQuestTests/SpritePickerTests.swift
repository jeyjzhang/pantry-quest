import XCTest
@testable import PantryQuest

final class SpritePickerTests: XCTestCase {
    private func names(_ title: String, tags: [String] = [], ingredients: [String] = [], steps: [String] = []) -> [String] {
        RecipeSpritePicker.sprites(title: title, tags: tags, ingredientNames: ingredients, steps: steps).map(\.name)
    }

    /// The generic layers alone, for titles that also have a signature dish sprite.
    private func generic(_ title: String, ingredients: [String] = []) -> [String] {
        RecipeSpritePicker.genericSprites(title: title, ingredientNames: ingredients).map(\.name)
    }

    // MARK: Ordering

    func testDishLeadsThenIngredientsThenStaples() {
        XCTAssertEqual(generic("Crispy Chili Garlic Noodles"), ["noodleBowl", "chili", "garlic"])
        XCTAssertEqual(generic("Chicken Noodle Soup"), ["soupBowl", "noodleBowl", "drumstick"])
        XCTAssertEqual(generic("Apple Pie"), ["pie", "apple"])
        XCTAssertEqual(generic("Fish Tacos"), ["taco", "fish"])
        XCTAssertEqual(generic("Garlic Butter Shrimp"), ["shrimp", "garlic", "butter"])
    }

    func testWithMovesTheSideDishBack() {
        XCTAssertEqual(generic("Spaghetti with Meatballs").first, "spaghetti")
        XCTAssertEqual(generic("Salmon with Lemon Rice").first, "fish")
    }

    func testLongerPhrasesWin() {
        XCTAssertEqual(generic("California Roll"), ["sushi"], "Not bread")
        XCTAssertEqual(generic("Southern Fried Chicken"), ["fryingPan", "drumstick"])
        XCTAssertEqual(generic("French Toast"), ["pancakes"])
        XCTAssertEqual(generic("Vanilla Ice Cream"), ["iceCream"], "Not milk")
        XCTAssertEqual(generic("Warm Goat Cheese Salad"), ["salad", "cheese"], "Goat cheese isn't goat meat")
        XCTAssertEqual(generic("Crab Cakes"), ["fryingPan", "shrimp"], "Not a birthday cake")
        XCTAssertEqual(generic("Matcha Latte").first, "tea")
    }

    func testIngredientLinesAvoidFalseFriends() {
        let picked = names("Weeknight Greens", ingredients: ["2 tbsp oyster sauce", "1 tbsp rice vinegar", "2 tsp corn starch", "1 tbsp fish sauce", "bok choy"])
        XCTAssertFalse(picked.contains("shrimp"))
        XCTAssertFalse(picked.contains("riceBowl"))
        XCTAssertFalse(picked.contains("corn"))
        XCTAssertFalse(picked.contains("fish"))
        XCTAssertEqual(picked.first, "leaf")
    }

    func testStaplesOnlyFillLeftoverRoom() {
        XCTAssertEqual(names("Grandma's Special", ingredients: ["garlic", "olive oil", "chicken thighs", "lemons"]),
                       ["drumstick", "lemon", "garlic"])
    }

    func testPluralsAndWholeWords() {
        XCTAssertEqual(generic("Roast", ingredients: ["3 carrots", "tomatoes"]).prefix(3), ["sheetPan", "carrot", "tomato"])
        XCTAssertTrue(generic("Berry Crumble", ingredients: ["2 cups blackberries"]).contains("berries"))
        XCTAssertFalse(names("Scodella", ingredients: ["codswallop"]).contains("fish"))
    }

    func testAccentsAreIgnored() {
        XCTAssertEqual(names("Jalapeño Poppers").first, "chili")
        XCTAssertEqual(names("Crème Brûlée"), ["cremeBrulee"])
    }

    // MARK: Fallback layers

    func testCuisineThenMethodThenCoveredDish() {
        XCTAssertEqual(RecipeSpritePicker.source(title: "Nonna's Sunday Special", tags: ["Italian"], ingredientNames: ["salt", "water"]), .cuisine)
        XCTAssertEqual(names("Nonna's Special", tags: ["Italian"], ingredients: ["salt"]), ["spaghetti"])

        let steps = ["Preheat the oven to 200°C.", "Bake for 20 minutes."]
        XCTAssertEqual(RecipeSpritePicker.source(title: "Mystery", ingredientNames: ["salt"], steps: steps), .method)
        XCTAssertEqual(names("Mystery", ingredients: ["salt"], steps: steps), ["sheetPan"])
        XCTAssertEqual(names("Mystery", ingredients: ["salt"], steps: ["Blend until smooth."]), ["smoothie"])

        XCTAssertEqual(names("Mystery", ingredients: ["water"]), ["cloche"])
        XCTAssertEqual(RecipeSpritePicker.source(title: "Mystery", ingredientNames: ["water"]), .coveredDish)
    }

    func testAlwaysAtLeastOneAndAtMostThree() {
        for title in ["", "x", "The Best Ever!!!", Self.dishes[0], "Chicken Beef Pork Lamb Fish Shrimp Tofu"] {
            let count = names(title).count
            XCTAssertTrue((1...3).contains(count), title)
        }
    }

    // MARK: Coverage

    /// Real dish names from many cuisines, judged on the title alone.
    static let dishes = [
        // Italian
        "Spaghetti Carbonara", "Margherita Pizza", "Lasagna Bolognese", "Mushroom Risotto", "Chicken Parmesan",
        "Tiramisu", "Minestrone", "Osso Buco", "Pesto Gnocchi", "Panna Cotta", "Bruschetta", "Focaccia",
        "Eggplant Parmigiana", "Cacio e Pepe", "Arancini", "Cannoli",
        // French
        "Coq au Vin", "Beef Bourguignon", "Ratatouille", "Quiche Lorraine", "Croque Monsieur", "French Onion Soup",
        "Crème Brûlée", "Croissants", "Niçoise Salad", "Chocolate Soufflé", "Crepes Suzette", "Tarte Tatin",
        // Mexican & Latin
        "Chicken Enchiladas", "Carne Asada Tacos", "Guacamole", "Chiles Rellenos", "Pozole Rojo", "Churros",
        "Elote", "Tres Leches Cake", "Arepas", "Feijoada", "Empanadas", "Ceviche", "Pupusas", "Black Bean Burrito",
        "Huevos Rancheros", "Mole Poblano", "Pico de Gallo",
        // Japanese
        "Chicken Teriyaki", "Tonkotsu Ramen", "Salmon Nigiri", "Miso Soup", "Okonomiyaki", "Chicken Katsu",
        "Gyoza", "Onigiri", "Tempura Shrimp", "Matcha Latte", "Mochi", "Yakitori", "Oyakodon",
        // Chinese
        "Kung Pao Chicken", "Mapo Tofu", "Pork Dumplings", "Char Siu Bao", "Egg Fried Rice", "Hot and Sour Soup",
        "Dan Dan Noodles", "Peking Duck", "Scallion Pancakes", "Sweet and Sour Pork", "Wonton Soup", "Congee",
        // Korean
        "Bibimbap", "Kimchi Jjigae", "Korean Fried Chicken", "Bulgogi", "Japchae", "Tteokbokki", "Kimbap",
        // Southeast Asian
        "Pad Thai", "Green Curry", "Tom Yum Soup", "Beef Pho", "Banh Mi", "Chicken Satay", "Nasi Goreng",
        "Laksa", "Beef Rendang", "Fresh Spring Rolls", "Mango Sticky Rice", "Chicken Adobo", "Massaman Curry",
        // Indian & South Asian
        "Butter Chicken", "Chana Masala", "Palak Paneer", "Lamb Biryani", "Dal Tadka", "Aloo Gobi", "Samosas",
        "Garlic Naan", "Mango Lassi", "Chicken Tikka Masala", "Masala Dosa", "Rogan Josh", "Gulab Jamun", "Chai",
        // Middle Eastern & Mediterranean
        "Falafel", "Hummus", "Shakshuka", "Chicken Shawarma", "Tabbouleh", "Baklava", "Lamb Kofta", "Fattoush",
        "Moussaka", "Spanakopita", "Greek Salad", "Lentil Soup", "Baba Ganoush", "Stuffed Grape Leaves", "Pita Bread",
        // African & Caribbean
        "Jollof Rice", "Doro Wat", "Bobotie", "Jerk Chicken", "Chicken Tagine", "Peri Peri Chicken", "Bunny Chow",
        "Plantain Fritters", "Oxtail Stew", "Callaloo",
        // European
        "Fish and Chips", "Shepherd's Pie", "Bangers and Mash", "Wiener Schnitzel", "Goulash", "Pierogi", "Borscht",
        "Paella", "Patatas Bravas", "Swedish Meatballs", "Beef Stroganoff", "Apple Strudel", "Full English Breakfast",
        "Spanish Tortilla", "Gazpacho", "Sticky Toffee Pudding", "Scones", "Bratwurst",
        // American
        "Classic Cheeseburger", "Mac and Cheese", "BBQ Pulled Pork", "Buttermilk Pancakes", "Chocolate Chip Cookies",
        "Clam Chowder", "Buffalo Wings", "Cornbread", "Apple Pie", "Meatloaf", "Pot Roast", "Grilled Cheese",
        "Lobster Roll", "Banana Bread", "Brownies", "Cinnamon Rolls", "Biscuits and Gravy", "Hot Dogs", "Caesar Salad",
        "Jambalaya", "Gumbo", "Key Lime Pie", "Pumpkin Pie", "Blueberry Muffins", "Belgian Waffles", "Deviled Eggs",
        "Chili Con Carne", "Baked Ziti", "Sloppy Joes", "Cobb Salad", "Fried Green Tomatoes", "Cheesecake",
        // Breakfast, drinks and snacks
        "Overnight Oats", "Avocado Toast", "Acai Bowl", "Green Smoothie", "Iced Coffee", "Hot Chocolate",
        "Strawberry Lemonade", "Sangria", "Margarita", "Trail Mix", "Granola Bars", "Popcorn", "Kale Chips",
        "Roasted Vegetables", "Stuffed Peppers", "Zucchini Fritters", "Sweet Potato Fries", "Garlic Mashed Potatoes",
        "Caprese Salad", "Watermelon Salad", "Fruit Salad", "Peanut Butter Cookies", "Lemon Bars", "Carrot Cake",
        "Red Velvet Cupcakes", "Glazed Donuts", "Strawberry Shortcake", "Chocolate Mousse", "Rice Pudding",
    ]

    func testAlmostEveryDishIsRecognizedFromItsTitle() {
        var misses: [String] = []
        for dish in Self.dishes where ![.signature, .titleOrIngredients].contains(RecipeSpritePicker.source(title: dish, ingredientNames: [])) {
            misses.append(dish)
        }
        let rate = 1 - Double(misses.count) / Double(Self.dishes.count)
        print("Sprite coverage: \(Self.dishes.count - misses.count)/\(Self.dishes.count) (\(Int(rate * 100))%). Misses: \(misses)")
        XCTAssertGreaterThanOrEqual(rate, 0.95, "Unrecognized: \(misses)")
    }

    /// Dishes the keyword lists were never tuned on: an honest measure of how often a new title fits.
    static let unseenDishes = [
        "Cajun Shrimp Pasta", "Lemon Herb Roast Chicken", "Thai Basil Chicken", "Sesame Ginger Salmon", "Beef and Broccoli",
        "Honey Garlic Pork Chops", "Creamy Tuscan Chicken", "Spinach Artichoke Dip", "Loaded Baked Potato Soup", "Chicken Pot Pie",
        "Vegetable Lasagna", "Beef Empanadas", "Chicken Tortilla Soup", "Pumpkin Spice Latte", "Pesto Pasta Salad",
        "Teriyaki Salmon Bowl", "Korean Beef Bowl", "Turkey Chili", "Sweet Potato Curry", "Coconut Shrimp",
        "Black Forest Cake", "Lemon Meringue Pie", "Peach Cobbler", "Banana Pudding", "Oatmeal Raisin Cookies",
        "Pecan Pie", "Chocolate Lava Cake", "Strawberry Cheesecake", "Blueberry Scones", "Cinnamon Sugar Donuts",
        "Garlic Parmesan Wings", "Pulled Pork Sandwich", "Philly Cheesesteak", "Reuben Sandwich", "Fish Tacos with Slaw",
        "Shrimp and Grits", "Chicken and Waffles", "Biscuits", "Eggs Benedict", "Breakfast Burrito",
        "Spanish Rice", "Mexican Street Corn", "Carnitas", "Chicken Fajitas", "Queso Dip",
        "Miso Glazed Eggplant", "Ma Po Eggplant", "Szechuan Green Beans", "Orange Chicken", "Lo Mein",
        "Chicken Tikka", "Paneer Butter Masala", "Vegetable Biryani", "Coconut Dal", "Aloo Paratha",
        "Pho Ga", "Bun Thit Nuong", "Tom Kha Gai", "Pad See Ew", "Thai Iced Tea",
        "Chicken Souvlaki", "Lamb Moussaka", "Tzatziki", "Greek Lemon Potatoes", "Pastitsio",
        "Swedish Cinnamon Buns", "Danish Pastry", "Belgian Fries", "Dutch Apple Pie", "German Potato Salad",
        "Irish Soda Bread", "Scotch Eggs", "Welsh Cakes", "Cornish Pasties", "Victoria Sponge",
        "Brazilian Cheese Bread", "Peruvian Chicken", "Argentinian Chimichurri Steak", "Cuban Sandwich", "Jamaican Patties",
        "Moroccan Lamb Tagine", "Egyptian Koshari", "Ethiopian Lentils", "Nigerian Puff Puff", "South African Malva Pudding",
        "Hawaiian Poke Bowl", "Spam Musubi", "Loco Moco", "Huli Huli Chicken", "Pineapple Upside Down Cake",
        "Zucchini Bread", "Cauliflower Rice", "Stuffed Mushrooms", "Caprese Skewers", "Roasted Red Pepper Soup",
        "Butternut Squash Soup", "Mushroom Stroganoff", "Lentil Shepherd's Pie", "Chickpea Curry", "Tofu Scramble",
        "Quinoa Salad", "Buddha Bowl", "Overnight Chia Pudding", "Protein Pancakes", "Cold Brew",
        "Espresso Martini", "Frozen Margarita", "Watermelon Juice", "Vanilla Milkshake", "Hot Toddy",
        "Garlic Knots", "Soft Pretzels", "Bagels", "Monkey Bread", "Dinner Rolls",
        "Clam Linguine", "Seafood Paella", "Lobster Bisque", "Crab Cakes", "Grilled Octopus",
    ]

    func testUnseenDishesMostlyFit() {
        let misses = Self.unseenDishes.filter { ![.signature, .titleOrIngredients].contains(RecipeSpritePicker.source(title: $0, ingredientNames: [])) }
        let rate = 1 - Double(misses.count) / Double(Self.unseenDishes.count)
        print("Unseen coverage: \(Self.unseenDishes.count - misses.count)/\(Self.unseenDishes.count) (\(Int(rate * 100))%). Misses: \(misses)")
        XCTAssertGreaterThanOrEqual(rate, 0.9)
    }

    func testEverySpriteIsDrawnCorrectly() {
        for sprite in SpriteLibrary.all {
            XCTAssertTrue(sprite.isRectangular, sprite.name)
            for row in sprite.rows {
                for key in row where key != "." {
                    XCTAssertNotNil(SpritePalette.color(for: key), "\(sprite.name) uses unknown color \(key)")
                }
            }
        }
        XCTAssertEqual(Set(SpriteLibrary.all.map(\.name)).count, SpriteLibrary.all.count - 1, "Names are unique (the pot has two frames)")
    }

    func testEveryRuleSpriteIsInTheLibrary() {
        let library = Set(SpriteLibrary.all)
        let rules = RecipeSpritePicker.signatureRules + RecipeSpritePicker.dishRules + RecipeSpritePicker.ingredientRules + RecipeSpritePicker.stapleRules
            + RecipeSpritePicker.cuisineRules + RecipeSpritePicker.methodRules
        for rule in rules {
            XCTAssertTrue(library.contains(rule.sprite), rule.sprite.name)
        }
    }

    // MARK: Signature dishes

    func testSignatureDishBecomesTheWholeCover() {
        XCTAssertEqual(names("Galbi Jjim (Braised Short Ribs)"), ["galbiJjim"])
        XCTAssertEqual(names("Hainanese Chicken Rice"), ["hainanChickenRice"])
        XCTAssertEqual(names("Spicy Wonton in Chili Oil (Din Tai Fung Style)"), ["spicyWontonChiliOil"])
        XCTAssertEqual(names("Shrimp and Pork Wonton Soup"), ["spicyWontonChiliOil"])
        XCTAssertEqual(names("Beef Chow Fun"), ["beefChowFun"])
        XCTAssertEqual(names("Pork Bone Soup with Gochujang Dipping Sauce"), ["porkBoneSoup"])
        XCTAssertEqual(names("Easy Lazy Bao (One Pan Method)"), ["lazyBao"])
        XCTAssertEqual(names("Chicken Udon Noodle Soup"), ["chickenUdonSoup"])
        XCTAssertEqual(names("Savory Sticky Rice Buns (Shao Mai Style)"), ["stickyRiceShumai"])
        XCTAssertEqual(names("Chinese Beef Flatbread"), ["beefFlatbread"])
        XCTAssertEqual(names("Chicken with Shiitake Mushroom"), ["shiitakeChicken"])
        XCTAssertEqual(names("Sesame Paste Noodle"), ["danDanNoodles"])
        XCTAssertEqual(names("Korean Fried Chicken"), ["koreanFriedChicken"])
    }

    func testTheDishNamedLastWins() {
        XCTAssertEqual(names("Kimchi Fried Rice"), ["friedRice"])
        XCTAssertEqual(names("Char Siu Bao"), ["lazyBao"])
        XCTAssertEqual(names("Xiao Long Bao"), ["xiaoLongBao"])
        XCTAssertEqual(names("Katsu Curry"), ["katsuCurry"])
        XCTAssertEqual(names("Tonkotsu Ramen with Chashu"), ["ramen"])
    }

    func testSignatureTagsWorkButTheTitleComesFirst() {
        XCTAssertEqual(names("Grandma's Sunday Pot", tags: ["hot pot"]), ["hotPot"])
        XCTAssertEqual(names("Mapo Tofu", tags: ["ramen night"]), ["mapoTofu"])
    }

    func testLookalikeWesternDishesKeepTheirOwnSprites() {
        XCTAssertFalse(names("Chicken and Dumplings").contains("gyoza"))
        XCTAssertFalse(names("Bing Cherry Pie").contains("beefFlatbread"))
        XCTAssertFalse(names("Phoenix Wings").contains("pho"))
        XCTAssertFalse(names("Teriyaki Chicken Rice Bowl").contains("hainanChickenRice"))
        XCTAssertEqual(RecipeSpritePicker.source(title: "Grandma's Pie", ingredientNames: []), .titleOrIngredients)
    }

    func testEveryKeywordAlonePicksItsOwnDish() {
        for rule in SignatureDishArt.rules {
            for keyword in rule.keywords {
                XCTAssertEqual(names(keyword), [rule.art.name], keyword)
            }
        }
    }

    func testSauceAndSeasoningNamesDontPickADish() {
        XCTAssertEqual(names("Beef and Broccoli in Oyster Sauce"), ["beefBroccoli"])
        XCTAssertNotEqual(names("Chipotle Adobo Chicken"), ["chickenAdobo"])
        XCTAssertNotEqual(names("Mango with Tajin"), ["tagineDish"])
        XCTAssertNotEqual(names("Beef Braised in Red Wine"), ["redWine"])
        XCTAssertEqual(names("Kimchi Pancake"), ["pajeon"])
        XCTAssertEqual(names("Beef Noodle Soup"), ["beefNoodleSoup"])
        XCTAssertEqual(names("Southern Fried Chicken"), ["southernFriedChicken"])
        XCTAssertEqual(names("Chicken Fried Rice"), ["friedRice"])
    }

    func testEverySignatureSpriteIsReachableAndFits() {
        XCTAssertEqual(Set(RecipeSpritePicker.signatureRules.map(\.sprite)), Set(SignatureDishArt.all))
        for sprite in SignatureDishArt.all {
            XCTAssertLessThanOrEqual(sprite.width, 24, sprite.name)
            XCTAssertLessThanOrEqual(sprite.height, 24, sprite.name)
        }
    }
}
