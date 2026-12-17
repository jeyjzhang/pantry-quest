import Foundation

/// Chooses up to three food sprites for a recipe without a photo. Plain rules, no AI:
///
/// 0. **A signature dish.** If the title or tags name a dish with its own detailed 24x24
///    sprite (ramen, bibimbap, galbi jjim…), that sprite is the whole cover.
/// 1. **Title and tags.** Dish words come first, the last one winning, because English
///    names end in the dish: "Chicken Noodle Soup" leads with soup. Then main
///    ingredients in the order they're written, then staples like garlic.
/// 2. **Ingredients**, in recipe order: main ingredients first, staples
///    (garlic, oil, butter, herbs…) only if there's still room.
/// 3. If nothing matched yet: **cuisine or occasion** words in the title or tags
///    ("Thai", "breakfast", "dessert").
/// 4. Then the **cooking method** in the steps: baking → sheet pan, frying → pan,
///    simmering → pot, blending → glass, and so on.
/// 5. Otherwise a **covered dish**. Every recipe gets something that fits.
enum RecipeSpritePicker {
    enum Kind: Int { case dish = 0, ingredient = 1, staple = 2 }

    struct Rule {
        let sprite: SpriteArt
        let kind: Kind
        let keywords: [String]
    }

    typealias L = SpriteLibrary

    // MARK: Rules

    /// Dishes with their own detailed sprite, generated with the art by tools/sprite-lab.
    /// Matched in titles and tags only; keywords are kept specific to each picture. Keywords go
    /// through the same rewrites as titles ("oyster sauce beef" must still match itself).
    static let signatureRules: [Rule] = SignatureDishArt.rules.map {
        Rule(sprite: $0.art, kind: .dish, keywords: $0.keywords.map { normalize($0).trimmingCharacters(in: .whitespaces) })
    }

    /// What a dish *is*. Matched in titles and tags only.
    static let dishRules: [Rule] = [
        Rule(sprite: L.soupBowl, kind: .dish, keywords: ["soup", "bisque", "gazpacho", "minestrone", "chowder", "borscht", "consomme", "pozole", "ramen soup", "egg drop", "dashi", "sinigang", "bak kut teh", "tom kha", "tom yum", "harira", "egusi", "posole", "menudo", "cioppino", "avgolemono", "ribollita", "pasta e fagioli", "caldo", "sopa", "bouillabaisse", "vichyssoise", "mulligatawny", "wonton soup", "ramen broth"]),
        Rule(sprite: L.potSteamA, kind: .dish, keywords: ["stew", "braise", "braised", "ragu", "goulash", "tagine", "gumbo", "hotpot", "hot pot", "cassoulet", "dal", "dhal", "daal", "chili con carne", "pot roast", "jjigae", "feijoada", "bourguignon", "stroganoff", "sauce", "gravy", "osso buco", "coq au vin", "doro wat", "misir wat", "sukiyaki", "shabu shabu", "haleem", "nihari", "ropa vieja", "picadillo", "fabada", "pisto", "sauerbraten", "paprikash", "etouffee", "haggis", "chakalaka", "bo kho", "callaloo", "cholent", "irish stew", "bigos", "pot au feu", "carbonnade", "cacciatore", "adobo"]),
        Rule(sprite: L.curry, kind: .dish, keywords: ["curry", "masala", "korma", "vindaloo", "tikka", "saag", "rendang", "massaman", "biryani", "makhani", "jalfrezi", "rogan josh", "keema", "aloo gobi", "bunny chow", "thali", "chana", "chole", "palak", "sambar", "rasam", "kadai", "karahi", "bhuna", "pasanda", "dhansak", "katsu curry", "nihari curry", "panang", "phanaeng", "kare", "kari"]),
        Rule(sprite: L.salad, kind: .dish, keywords: ["salad", "slaw", "coleslaw", "tabbouleh", "panzanella", "fattoush", "caprese", "nicoise", "bowl salad", "gado gado", "larb", "som tam", "chaat", "crudites", "poke salad", "waldorf", "cobb", "chopped", "horiatiki", "kachumber", "ensalada", "insalata", "salade"]),
        Rule(sprite: L.noodleBowl, kind: .dish, keywords: ["noodle", "ramen", "udon", "soba", "pho", "laksa", "lo mein", "chow mein", "pad thai", "yakisoba", "japchae", "dan dan", "pad see ew", "bun cha", "mee goreng", "mee", "khao soi", "bun bo hue", "cao lau", "pancit", "jjajangmyeon", "naengmyeon", "kalguksu", "lagman", "spaetzle", "koshari", "biang biang", "cold noodles", "zoodles", "bun thit", "bun bo"]),
        Rule(sprite: L.spaghetti, kind: .dish, keywords: ["spaghetti", "pasta", "linguine", "fettuccine", "penne", "rigatoni", "lasagna", "lasagne", "carbonara", "bolognese", "alfredo", "gnocchi", "ravioli", "tortellini", "macaroni", "mac and cheese", "orzo", "cacio e pepe", "puttanesca", "pappardelle", "ziti", "tagliatelle", "fusilli", "farfalle"]),
        Rule(sprite: L.riceBowl, kind: .dish, keywords: ["rice", "bibimbap", "donburi", "poke", "risotto", "pilaf", "pilau", "jambalaya", "paella", "katsudon", "gyudon", "oyakodon", "rice bowl", "grain bowl", "buddha bowl", "arroz", "arancini", "tteokbokki", "nasi", "nasi lemak", "khichdi", "pulao", "mansaf", "maqluba", "kedgeree", "omurice", "chicken rice", "jollof", "dirty rice", "fried rice", "sticky rice", "loco moco", "tahdig", "machboos", "kabsa"]),
        Rule(sprite: L.porridge, kind: .dish, keywords: ["oatmeal", "porridge", "oats", "congee", "jook", "granola", "muesli", "cereal", "chia pudding", "grits", "upma", "fufu", "pap", "ugali", "polenta porridge", "kasha", "semolina", "cream of wheat", "overnight oats"]),
        Rule(sprite: L.wok, kind: .dish, keywords: ["stir fry", "stirfry", "kung pao", "teriyaki", "sweet and sour", "chop suey", "general tso", "orange chicken", "mapo", "bulgogi", "lo mein stir", "pad kra pao", "cashew chicken", "mongolian", "lomo saltado", "char kway teow", "kway teow", "chow fun", "pad prik", "drunken noodles", "garlic stir", "jjajang"]),
        Rule(sprite: L.pizza, kind: .dish, keywords: ["pizza", "calzone", "flatbread", "stromboli", "pissaladiere", "lahmacun", "manakish pizza", "pide", "khachapuri pizza", "tarte flambee", "flammkuchen", "pinsa", "focaccia pizza"]),
        Rule(sprite: L.burger, kind: .dish, keywords: ["burger", "cheeseburger", "hamburger", "slider", "smash burger", "sloppy joe"]),
        Rule(sprite: L.sandwich, kind: .dish, keywords: ["sandwich", "sub", "hoagie", "panini", "blt", "club", "toastie", "grilled cheese", "melt", "banh mi", "cubano", "reuben", "po boy", "croque", "muffuletta", "francesinha", "smorrebrod", "tramezzino", "bocadillo", "torta", "sando", "katsu sando", "pambazo", "chivito", "arepa sandwich", "lobster roll", "chopped cheese", "shawarma sandwich", "toast sandwich", "cheesesteak", "cheese steak", "french dip", "beef on weck"]),
        Rule(sprite: L.taco, kind: .dish, keywords: ["taco", "tostada", "nachos", "quesadilla", "enchilada", "fajita", "tamale", "chilaquiles", "elote", "carnitas", "barbacoa", "al pastor", "birria", "huevos rancheros", "mole", "sopes", "gorditas", "flautas", "taquitos", "tlayuda", "memelas", "panuchos", "esquites", "tinga", "cochinita"]),
        Rule(sprite: L.burrito, kind: .dish, keywords: ["burrito", "wrap", "chimichanga", "kati roll", "frankie", "lettuce wrap"]),
        Rule(sprite: L.sushi, kind: .dish, keywords: ["sushi", "nigiri", "maki", "sashimi", "temaki", "chirashi", "california roll"]),
        Rule(sprite: L.onigiri, kind: .dish, keywords: ["onigiri", "rice ball", "musubi", "kimbap", "gimbap"]),
        Rule(sprite: L.dumpling, kind: .dish, keywords: ["dumpling", "gyoza", "potsticker", "wonton", "momo", "pierogi", "pierogy", "empanada", "samosa", "mandu", "xiaolongbao", "pelmeni", "dim sum", "shumai", "siu mai", "har gow", "khinkali", "spring roll", "egg roll", "pasty", "lumpia", "goi cuon", "pirozhki", "piroshki", "pastelitos", "manti", "jiaozi", "bao zi", "dolma", "dolmades", "stuffed grape leaves", "idli", "vada", "knish", "kreplach", "maultaschen", "ravioli fritti", "patty", "patties", "jamaican patty", "beef patty"]),
        Rule(sprite: L.bao, kind: .dish, keywords: ["bao", "steamed bun", "mantou", "char siu", "pork bun"]),
        Rule(sprite: L.skewer, kind: .dish, keywords: ["kebab", "kabob", "kebob", "skewer", "satay", "yakitori", "souvlaki", "shawarma", "gyro", "bbq", "barbecue", "barbeque", "shish", "kofta", "anticucho", "suya", "brochette", "grilled", "tandoori", "galbi", "kalbi", "korean bbq", "churrasco", "rotisserie", "spiedini", "pinchos", "chuan", "kushiyaki", "mixed grill", "shashlik", "cevapi"]),
        Rule(sprite: L.hotDog, kind: .dish, keywords: ["hot dog", "hotdog", "corn dog", "chili dog"]),
        Rule(sprite: L.fryingPan, kind: .dish, keywords: ["omelette", "omelet", "frittata", "hash", "skillet", "fritter", "pan fried", "fried", "tortilla espanola", "latke", "rosti", "okonomiyaki", "pajeon", "schnitzel", "katsu", "tempura", "croquette", "full english", "fry up", "pakora", "bhaji", "kibbeh", "coxinha", "acaraje", "sisig", "croqueta", "hush puppies", "bitterballen", "bubble and squeak", "tonkatsu", "karaage", "chicken fried", "fried chicken", "pan con tomate", "migas", "huevos", "pancake roll", "tostones", "mofongo", "crab cake", "fish cake", "fishcake", "rice cake", "potato cake", "salmon cake", "corn cake", "spanish tortilla", "tortilla de patatas"]),
        Rule(sprite: L.sheetPan, kind: .dish, keywords: ["casserole", "traybake", "tray bake", "sheet pan", "gratin", "bake", "baked", "roast", "roasted", "moussaka", "enchilada bake", "hotdish", "shepherd s pie", "cottage pie", "bobotie", "pastitsio", "tartiflette", "enchilada casserole", "lasagne bake", "nachos bake", "sheet tray", "dauphinoise", "hasselback"]),
        Rule(sprite: L.mixingBowl, kind: .dish, keywords: ["batter", "dough", "frosting", "icing", "meringue", "whipped cream", "buttercream", "starter", "marinade", "dip", "dressing", "vinaigrette", "aioli", "mayonnaise", "hummus", "guacamole", "tzatziki", "salsa", "chutney", "pico de gallo", "chimichurri", "raita", "romesco", "muhammara", "labneh dip", "queso dip", "spread", "nut butter"]),
        Rule(sprite: L.cake, kind: .dish, keywords: ["cake", "cheesecake", "torte", "sponge", "gateau", "tiramisu", "shortcake", "bundt", "pavlova", "tres leches", "roulade", "layer cake", "birthday"]),
        Rule(sprite: L.cupcake, kind: .dish, keywords: ["cupcake", "fairy cake"]),
        Rule(sprite: L.pie, kind: .dish, keywords: ["pie", "tart", "quiche", "galette", "cobbler", "crumble", "crisp", "pot pie", "tarte", "strudel", "baklava", "frangipane", "clafoutis", "spanakopita", "borek", "burek", "pastilla", "pastel de nata", "pasteis de nata", "tourtiere", "bakewell", "frito pie", "hand pie", "pop tart", "mince pie", "banoffee"]),
        Rule(sprite: L.donut, kind: .dish, keywords: ["donut", "doughnut", "beignet", "churro", "cruller", "zeppole", "malasada", "loukoumades", "fritelle", "gulab jamun", "jalebi", "sopapilla", "funnel cake", "fritter cake", "bomboloni", "sufganiyot", "oliebollen", "puff puff", "bofrot", "mandazi"]),
        Rule(sprite: L.croissant, kind: .dish, keywords: ["croissant", "pastry", "pastries", "danish", "pain au chocolat", "puff", "palmier", "kouign amann", "rugelach", "eclair", "profiterole", "choux", "cannoli", "turnover"]),
        Rule(sprite: L.pancakes, kind: .dish, keywords: ["pancake", "crepe", "hotcake", "flapjack", "blini", "dosa", "french toast", "dutch baby", "hoecake", "johnnycake", "uttapam", "hotteok", "kaiserschmarrn", "boxty", "poffertjes", "okonomi", "aebleskiver", "pikelet", "drop scone", "crumpet", "cachapa", "injera pancake"]),
        Rule(sprite: L.waffle, kind: .dish, keywords: ["waffle", "stroopwafel"]),
        Rule(sprite: L.muffin, kind: .dish, keywords: ["muffin", "scone", "biscuit", "madeleine", "popover", "financier"]),
        Rule(sprite: L.cookie, kind: .dish, keywords: ["cookie", "biscotti", "shortbread", "snickerdoodle", "macaron", "macaroon", "brownie", "blondie", "bar", "bars", "gingerbread", "alfajor", "florentine", "amaretti", "polvoron", "fudge", "candy", "brittle", "toffee", "ladoo", "laddu", "barfi", "burfi", "brigadeiro", "smores", "s mores", "energy ball", "energy bites", "protein ball", "bliss ball", "crackers", "rice krispie", "krispie", "rocky road", "nanaimo", "lebkuchen", "speculoos", "pfeffernusse", "mooncake", "wafer"]),
        Rule(sprite: L.iceCream, kind: .dish, keywords: ["ice cream", "gelato", "sorbet", "popsicle", "sundae", "frozen yogurt", "semifreddo", "granita", "kulfi", "affogato", "ice pop", "bingsu", "halo halo", "eton mess ice", "nice cream", "paleta", "raspado", "shave ice", "snow cone"]),
        Rule(sprite: L.pudding, kind: .dish, keywords: ["pudding", "flan", "custard", "panna cotta", "creme brulee", "mousse", "trifle", "souffle", "posset", "jello", "rice pudding", "bread pudding", "kheer", "mochi", "halwa", "halva", "eton mess", "sticky toffee", "malva", "payasam", "flan de leche", "leche flan", "natilla", "arroz con leche", "bread and butter pudding", "yorkshire pudding", "sago"]),
        Rule(sprite: L.bread, kind: .dish, keywords: ["bread", "loaf", "baguette", "toast", "focaccia", "brioche", "naan", "pita", "roll", "sourdough", "cornbread", "challah", "bagel", "pretzel", "ciabatta", "bun", "buns", "chapati", "roti", "paratha", "tortillas", "crostini", "bruschetta", "garlic bread", "babka", "stollen", "panettone", "injera", "arepa", "pupusa", "pav", "pao de queijo", "msemen", "kanelbullar", "welsh rarebit", "naan bread", "manakish", "zaatar bread", "simit", "lavash", "bammy", "johnny bread", "soda bread", "scone bread", "damper", "puri", "bhatura", "kulcha", "khachapuri", "langos", "pogaca", "knots", "garlic knots", "pull apart"]),
        Rule(sprite: L.coffee, kind: .dish, keywords: ["coffee", "latte", "espresso", "cappuccino", "mocha", "cold brew", "frappe", "americano", "cortado", "hot chocolate", "cocoa drink"]),
        Rule(sprite: L.tea, kind: .dish, keywords: ["tea", "chai", "matcha", "tisane", "infusion", "boba", "matcha latte", "chai latte", "london fog", "thai iced tea", "milk tea"]),
        Rule(sprite: L.smoothie, kind: .dish, keywords: ["smoothie", "shake", "milkshake", "juice", "lassi", "lemonade", "agua fresca", "horchata", "slushie", "frappe", "soda", "kombucha", "acai", "acai bowl", "smoothie bowl", "frappuccino", "milk tea", "bubble tea", "tepache", "ayran", "falooda"]),
        Rule(sprite: L.wineGlass, kind: .dish, keywords: ["cocktail", "sangria", "margarita", "mojito", "spritz", "punch", "martini", "negroni", "daiquiri", "mimosa", "mulled", "eggnog", "toddy", "old fashioned", "paloma", "bellini", "mocktail", "sake bomb", "highball", "whiskey sour", "julep", "caipirinha", "pisco", "hot toddy", "gimlet", "cosmopolitan", "spritzer", "shandy"]),
        Rule(sprite: L.sauceBottle, kind: .dish, keywords: ["hot sauce", "barbecue sauce", "bbq sauce", "teriyaki sauce", "sauce bottle", "ketchup", "condiment"]),
        Rule(sprite: L.jar, kind: .dish, keywords: ["jam", "jelly jar", "preserves", "marmalade", "pickle", "pickles", "pickled", "kimchi", "sauerkraut", "compote", "curd", "chutney jar", "relish", "confit", "ferment"]),
    ]

    /// What's in it. Matched in titles, tags and ingredient lines.
    static let ingredientRules: [Rule] = [
        Rule(sprite: L.drumstick, kind: .ingredient, keywords: ["chicken", "turkey", "duck", "drumstick", "thigh", "wing", "poultry", "quail", "goose", "hen", "karaage", "tandoori", "wings", "nuggets", "tenders", "adobo chicken", "chicken adobo", "pollo"]),
        Rule(sprite: L.steak, kind: .ingredient, keywords: ["beef", "steak", "lamb", "brisket", "pork", "veal", "venison", "mince", "ribeye", "sirloin", "short rib", "ribs", "chop", "chops", "oxtail", "bison", "goat", "mutton", "meatball", "meatloaf", "tenderloin", "flank", "carne asada", "jerky", "biltong", "frikadeller", "lechon", "carnitas", "barbacoa", "pulled pork", "kofta", "koftas", "meatballs", "short ribs", "osso", "tibs", "bulgogi beef", "galbi"]),
        Rule(sprite: L.bacon, kind: .ingredient, keywords: ["bacon", "pancetta", "prosciutto", "ham", "guanciale", "lardon", "speck", "jamon"]),
        Rule(sprite: L.sausage, kind: .ingredient, keywords: ["sausage", "chorizo", "bratwurst", "salami", "pepperoni", "kielbasa", "frankfurter", "andouille", "merguez", "nduja", "spam", "hot dogs", "linguica", "currywurst", "toad in the hole", "bangers", "pigs in a blanket", "charcuterie", "boudin", "morcilla", "sobrasada"]),
        Rule(sprite: L.shrimp, kind: .ingredient, keywords: ["shrimp", "prawn", "scampi", "lobster", "crab", "crawfish", "crayfish", "scallop", "langoustine", "squid", "calamari", "octopus", "clam", "mussel", "oyster", "seafood", "takoyaki", "paella marinera", "gumbo seafood"]),
        Rule(sprite: L.fish, kind: .ingredient, keywords: ["fish", "salmon", "tuna", "cod", "halibut", "tilapia", "trout", "anchovy", "sardine", "mackerel", "snapper", "sea bass", "bass", "mahi", "haddock", "swordfish", "catfish", "branzino", "eel", "lox", "ceviche", "bacalao", "gravlax", "kedgeree fish", "fish pie", "fish fry", "fishcake", "poke"]),
        Rule(sprite: L.tofu, kind: .ingredient, keywords: ["tofu", "tempeh", "seitan", "edamame"]),
        Rule(sprite: L.beans, kind: .ingredient, keywords: ["bean", "chickpea", "lentil", "garbanzo", "falafel", "black eyed pea", "split pea", "refried", "pinto", "cannellini", "kidney", "borlotti", "fava", "mung", "legume"]),
        Rule(sprite: L.egg, kind: .ingredient, keywords: ["egg", "yolk", "shakshuka", "benedict", "deviled", "tamago", "chawanmushi", "omurice", "tamagoyaki", "scotch egg", "egg salad", "frittata egg", "quiche egg", "huevos"]),
        Rule(sprite: L.cheese, kind: .ingredient, keywords: ["cheese", "parmesan", "parmigiano", "cheddar", "mozzarella", "feta", "ricotta", "halloumi", "paneer", "gruyere", "brie", "burrata", "mascarpone", "gouda", "queso", "pecorino", "goat cheese", "camembert", "provolone", "manchego", "fontina", "raclette", "fondue", "cotija", "stilton", "gorgonzola", "queso fresco", "cheese board", "mac", "rarebit", "khachapuri", "saganaki", "pao de queijo"]),
        Rule(sprite: L.noodleBowl, kind: .ingredient, keywords: ["noodle", "ramen", "udon", "soba", "vermicelli", "rice stick", "glass noodle"]),
        Rule(sprite: L.spaghetti, kind: .ingredient, keywords: ["spaghetti", "pasta", "linguine", "fettuccine", "penne", "rigatoni", "macaroni", "orzo", "lasagna sheet", "pappardelle", "fusilli", "farfalle", "ziti", "tagliatelle", "bucatini", "conchiglie"]),
        Rule(sprite: L.riceBowl, kind: .ingredient, keywords: ["rice", "quinoa", "couscous", "bulgur", "farro", "barley", "millet", "freekeh", "arborio", "basmati", "jasmine rice", "sushi rice"]),
        Rule(sprite: L.porridge, kind: .ingredient, keywords: ["oat", "oats", "oatmeal", "granola", "chia"]),
        Rule(sprite: L.tomato, kind: .ingredient, keywords: ["tomato", "marinara", "passata", "salsa", "tomatillo"]),
        Rule(sprite: L.potato, kind: .ingredient, keywords: ["potato", "fries", "hash brown", "mash", "mashed", "yukon", "russet", "tater", "yam", "sweet potato", "cassava", "taro", "aloo", "patatas", "papas", "poutine", "chips", "crisps", "gnocchi potato", "colcannon", "stamppot", "rosti potato", "latkes", "tots"]),
        Rule(sprite: L.carrot, kind: .ingredient, keywords: ["carrot", "parsnip", "turnip", "radish", "beet", "beetroot", "daikon", "celeriac", "rutabaga"]),
        Rule(sprite: L.corn, kind: .ingredient, keywords: ["corn", "polenta", "hominy", "masa", "sweetcorn", "cornmeal", "popcorn", "succotash", "elote", "esquites", "tortilla chip"]),
        Rule(sprite: L.broccoli, kind: .ingredient, keywords: ["broccoli", "cauliflower", "broccolini", "brussels sprout", "romanesco", "asparagus", "green bean", "artichoke", "celery", "okra", "gobi", "veggie", "vegetable", "vegetables", "veg"]),
        Rule(sprite: L.avocado, kind: .ingredient, keywords: ["avocado", "guacamole", "avo"]),
        Rule(sprite: L.bellPepper, kind: .ingredient, keywords: ["bell pepper", "capsicum", "poblano", "sweet pepper", "pimento", "pimiento", "zucchini", "courgette", "cucumber", "green pepper", "peppers"]),
        Rule(sprite: L.eggplant, kind: .ingredient, keywords: ["eggplant", "aubergine", "brinjal", "baba ganoush", "ratatouille"]),
        Rule(sprite: L.mushroom, kind: .ingredient, keywords: ["mushroom", "shiitake", "portobello", "portabella", "cremini", "chanterelle", "porcini", "enoki", "oyster mushroom", "truffle oil", "morel", "maitake"]),
        Rule(sprite: L.pumpkin, kind: .ingredient, keywords: ["pumpkin", "squash", "butternut", "acorn squash", "kabocha", "spaghetti squash", "delicata", "gourd"]),
        Rule(sprite: L.leaf, kind: .ingredient, keywords: ["spinach", "kale", "chard", "cabbage", "bok choy", "pak choi", "collard", "lettuce", "arugula", "rocket", "romaine", "greens", "watercress", "endive", "radicchio", "pesto", "microgreen", "sprout", "seaweed", "nori", "matcha", "callaloo", "grape leaves", "vine leaves", "saag", "palak", "methi", "moringa", "sorrel", "purslane"]),
        Rule(sprite: L.chili, kind: .ingredient, keywords: ["chili", "chile", "chilli", "jalapeno", "gochujang", "sriracha", "cayenne", "habanero", "serrano", "chipotle", "harissa", "sambal", "gochugaru", "thai chili", "scotch bonnet", "spicy", "hot sauce", "chili flakes", "buffalo", "nashville hot", "arrabbiata", "diavola", "piri piri", "peri peri", "tteokbokki", "kimchi spicy", "hot honey"]),
        Rule(sprite: L.lemon, kind: .ingredient, keywords: ["lemon", "lime", "citrus", "yuzu", "limoncello", "key lime", "grapefruit", "kumquat", "bergamot"]),
        Rule(sprite: L.orange, kind: .ingredient, keywords: ["orange", "clementine", "mandarin", "tangerine", "peach", "apricot", "mango", "nectarine", "papaya", "persimmon", "passion fruit", "satsuma", "blood orange"]),
        Rule(sprite: L.apple, kind: .ingredient, keywords: ["apple", "pear", "quince", "cider", "applesauce"]),
        Rule(sprite: L.banana, kind: .ingredient, keywords: ["banana", "plantain", "tostones", "maduros", "mofongo", "plantains"]),
        Rule(sprite: L.strawberry, kind: .ingredient, keywords: ["strawberry", "raspberry", "rhubarb", "watermelon", "pomegranate", "guava", "lychee", "dragon fruit"]),
        Rule(sprite: L.berries, kind: .ingredient, keywords: ["blueberry", "berry", "blackberry", "cranberry", "huckleberry", "currant", "acai", "elderberry", "boysenberry", "gooseberry", "mixed berries"]),
        Rule(sprite: L.cherries, kind: .ingredient, keywords: ["cherry", "plum", "prune", "sour cherry", "black forest"]),
        Rule(sprite: L.grapes, kind: .ingredient, keywords: ["grape", "raisin", "sultana", "fig", "dates", "medjool"]),
        Rule(sprite: L.peanut, kind: .ingredient, keywords: ["peanut", "almond", "walnut", "cashew", "pecan", "pistachio", "hazelnut", "nut", "macadamia", "praline", "marzipan", "nutella", "tahini", "sesame", "pine nut", "coconut", "trail mix", "granola mix", "mixed nuts", "nut mix"]),
        Rule(sprite: L.chocolateBar, kind: .ingredient, keywords: ["chocolate", "cocoa", "cacao", "fudge", "ganache", "chocolate chip", "nutella"]),
        Rule(sprite: L.bread, kind: .ingredient, keywords: ["bread", "baguette", "pita", "naan", "breadcrumb", "panko", "sourdough", "bun", "brioche", "ciabatta", "croutons", "focaccia", "tortilla", "wrap", "puff pastry", "phyllo", "filo"]),
        Rule(sprite: L.jar, kind: .ingredient, keywords: ["jam", "honey", "jelly", "preserves", "pickle", "pickled", "syrup", "maple", "kimchi", "molasses", "agave", "marmalade", "miso", "capers", "olives", "olive"]),
        Rule(sprite: L.milk, kind: .ingredient, keywords: ["yogurt", "yoghurt", "kefir", "labneh", "skyr", "condensed milk", "evaporated milk", "dulce de leche", "custard"]),
        Rule(sprite: L.coffee, kind: .ingredient, keywords: ["coffee", "espresso", "instant coffee"]),
        Rule(sprite: L.wineGlass, kind: .ingredient, keywords: ["red wine", "rum", "bourbon", "whiskey", "whisky", "brandy", "vodka", "tequila", "gin", "sake", "beer", "stout", "champagne", "prosecco", "liqueur", "port", "sherry"]),
    ]

    /// In almost every recipe, so they only fill leftover room.
    static let stapleRules: [Rule] = [
        Rule(sprite: L.garlic, kind: .staple, keywords: ["garlic", "clove", "cloves"]),
        Rule(sprite: L.onion, kind: .staple, keywords: ["onion", "shallot", "scallion", "leek", "spring onion", "green onion", "chive"]),
        Rule(sprite: L.leaf, kind: .staple, keywords: ["basil", "parsley", "cilantro", "coriander", "mint", "dill", "thyme", "rosemary", "sage", "oregano", "tarragon", "bay leaf", "herb", "lemongrass", "curry leaves"]),
        Rule(sprite: L.butter, kind: .staple, keywords: ["butter", "ghee", "margarine"]),
        Rule(sprite: L.milk, kind: .staple, keywords: ["milk", "cream", "buttermilk", "half and half", "creme fraiche", "sour cream"]),
        Rule(sprite: L.oilBottle, kind: .staple, keywords: ["oil", "olive oil"]),
        Rule(sprite: L.sauceBottle, kind: .staple, keywords: ["soy", "tamari", "hoisin", "worcestershire", "vinegar", "mirin", "oyster sauce", "ponzu", "sauce"]),
        Rule(sprite: L.wineGlass, kind: .staple, keywords: ["wine"]),
    ]

    /// Cuisines and occasions, used only when nothing else matched.
    static let cuisineRules: [Rule] = [
        Rule(sprite: L.spaghetti, kind: .dish, keywords: ["italian", "tuscan", "sicilian", "roman", "neapolitan"]),
        Rule(sprite: L.taco, kind: .dish, keywords: ["mexican", "tex mex", "oaxacan", "yucatan"]),
        Rule(sprite: L.sushi, kind: .dish, keywords: ["japanese", "izakaya"]),
        Rule(sprite: L.dumpling, kind: .dish, keywords: ["chinese", "cantonese", "sichuan", "szechuan", "hunan", "taiwanese", "shanghai", "lunar new year"]),
        Rule(sprite: L.riceBowl, kind: .dish, keywords: ["korean", "filipino", "spanish", "valencian", "hawaiian", "persian", "iranian"]),
        Rule(sprite: L.curry, kind: .dish, keywords: ["indian", "thai", "sri lankan", "malaysian", "indonesian", "pakistani", "bangladeshi", "nepali", "burmese", "punjabi", "goan", "keralan"]),
        Rule(sprite: L.noodleBowl, kind: .dish, keywords: ["vietnamese", "cambodian", "laotian", "singaporean"]),
        Rule(sprite: L.croissant, kind: .dish, keywords: ["french", "parisian", "provencal", "brunch pastry"]),
        Rule(sprite: L.salad, kind: .dish, keywords: ["greek", "mediterranean", "healthy", "light", "fresh", "summer", "vegan", "vegetarian", "plant based", "raw", "keto", "paleo", "whole30"]),
        Rule(sprite: L.skewer, kind: .dish, keywords: ["middle eastern", "lebanese", "turkish", "israeli", "syrian", "levantine", "afghan", "cookout", "tailgate", "camping", "campfire"]),
        Rule(sprite: L.burger, kind: .dish, keywords: ["american", "diner", "game day", "fast food"]),
        Rule(sprite: L.potSteamA, kind: .dish, keywords: ["ethiopian", "moroccan", "west african", "nigerian", "ghanaian", "hungarian", "irish", "russian", "ukrainian", "polish", "winter", "comfort", "slow cooker", "crockpot", "instant pot", "pressure cooker", "one pot", "dutch oven", "dinner", "weeknight", "supper"]),
        Rule(sprite: L.drumstick, kind: .dish, keywords: ["caribbean", "jamaican", "southern", "soul food", "cajun", "creole", "peruvian", "jerk", "thanksgiving", "holiday", "christmas", "sunday"]),
        Rule(sprite: L.sausage, kind: .dish, keywords: ["german", "austrian", "bavarian", "oktoberfest"]),
        Rule(sprite: L.pie, kind: .dish, keywords: ["british", "english", "scottish", "welsh", "australian", "pub"]),
        Rule(sprite: L.taco, kind: .dish, keywords: ["latin", "salvadoran", "colombian", "venezuelan", "cuban", "brazilian", "argentinian"]),
        Rule(sprite: L.pancakes, kind: .dish, keywords: ["breakfast", "morning"]),
        Rule(sprite: L.egg, kind: .dish, keywords: ["brunch"]),
        Rule(sprite: L.cake, kind: .dish, keywords: ["dessert", "sweet", "treat", "party", "celebration", "baking", "bake sale", "valentine"]),
        Rule(sprite: L.cookie, kind: .dish, keywords: ["snack", "lunchbox", "kids", "after school"]),
        Rule(sprite: L.sandwich, kind: .dish, keywords: ["lunch", "picnic", "packed lunch"]),
        Rule(sprite: L.smoothie, kind: .dish, keywords: ["drink", "beverage", "refreshing"]),
        Rule(sprite: L.wineGlass, kind: .dish, keywords: ["happy hour", "aperitivo", "date night", "appetizer", "starter", "tapas", "canape", "hors d oeuvre"]),
        Rule(sprite: L.potato, kind: .dish, keywords: ["side", "side dish"]),
    ]

    /// Cooking methods, read from the steps when nothing else matched.
    static let methodRules: [Rule] = [
        Rule(sprite: L.sheetPan, kind: .dish, keywords: ["bake", "baked", "oven", "roast", "roasted", "preheat", "sheet pan", "baking sheet", "baking dish", "broil"]),
        Rule(sprite: L.fryingPan, kind: .dish, keywords: ["fry", "fried", "saute", "sear", "skillet", "frying pan", "pan fry", "brown the", "griddle"]),
        Rule(sprite: L.potSteamA, kind: .dish, keywords: ["simmer", "boil", "stew", "saucepan", "pot", "slow cooker", "pressure cook", "poach", "braise"]),
        Rule(sprite: L.skewer, kind: .dish, keywords: ["grill", "grilled", "barbecue", "char", "skewer", "smoke", "smoker"]),
        Rule(sprite: L.wok, kind: .dish, keywords: ["wok", "stir fry", "stir fried", "toss over high heat"]),
        Rule(sprite: L.bao, kind: .dish, keywords: ["steam", "steamer", "steamed"]),
        Rule(sprite: L.smoothie, kind: .dish, keywords: ["blend", "blender", "puree", "food processor"]),
        Rule(sprite: L.iceCream, kind: .dish, keywords: ["freeze", "freezer", "frozen", "churn"]),
        Rule(sprite: L.pudding, kind: .dish, keywords: ["chill", "refrigerate", "set in the fridge", "fridge"]),
        Rule(sprite: L.mixingBowl, kind: .dish, keywords: ["whisk", "mix", "stir", "beat", "combine", "fold", "knead", "toss", "bowl"]),
        Rule(sprite: L.bread, kind: .dish, keywords: ["toast", "toaster"]),
    ]

    /// Phrases rewritten before matching so they don't trigger the wrong sprite.
    static let rewrites: [(String, String)] = [
        ("bouillon", "stock"), ("chocolate chips", "chocolate"), ("chocolate chip", "chocolate"), ("tortilla chips", "tortilla chip"), ("pita chips", "pita"), ("kale chips", "kale"), ("olive oil", "oil"), ("extra virgin", "oil"), ("sesame oil", "oil"), ("vegetable oil", "oil"), ("oyster sauce", "sauce"), ("rice noodle", "noodle"), ("egg noodle", "noodle"),
        ("rice paper", "wrapper"), ("rice flour", "flour"), ("rice vinegar", "vinegar"), ("rice wine", "wine"), ("cider vinegar", "vinegar"),
        ("corn starch", "cornstarch"), ("corn syrup", "syrup"), ("corn flour", "cornflour"),
        ("fish sauce", "sauce"), ("red pepper flakes", "chili flakes"), ("crushed red pepper", "chili flakes"),
        ("chicken stock", "stock"), ("chicken broth", "stock"), ("beef stock", "stock"), ("beef broth", "stock"),
        ("vegetable stock", "stock"), ("vegetable broth", "stock"),
        ("cream of tartar", "tartar"), ("coconut milk", "coconut"), ("coconut cream", "coconut"),
        ("cream cheese", "cheese"), ("peanut butter", "peanut"), ("almond milk", "almond"), ("oat milk", "oat"),
        ("egg wash", "wash"), ("egg white", "eggs"), ("egg yolk", "eggs"),
        ("black pepper", "pepper"), ("white pepper", "pepper"), ("lemon pepper", "pepper"),
        ("chili powder", "chili"), ("ice cubes", "ice"), ("hot water", "water"),
        ("garlic powder", "garlic"), ("onion powder", "onion"), ("baking powder", "leavening"), ("baking soda", "leavening"),
        ("sugar snap", "snap pea"), ("butter lettuce", "lettuce"),
    ]

    // MARK: Picking

    struct Input: Hashable {
        var title: String
        var tags: [String] = []
        var ingredients: [String] = []
        var steps: [String] = []
    }

    static func sprites(title: String, tags: [String] = [], ingredientNames: [String], steps: [String] = [], limit: Int = 3) -> [SpriteArt] {
        let input = Input(title: title, tags: tags, ingredients: ingredientNames, steps: steps)
        let key = NSNumber(value: input.hashValue &+ limit)
        if let cached = cache.object(forKey: key), cached.input == input {
            return cached.sprites
        }
        let picked = pick(input, limit: limit)
        cache.setObject(CacheEntry(input: input, sprites: picked), forKey: key)
        return picked
    }

    /// Which layer produced the cover; tests use it to measure coverage.
    enum Source: Equatable { case signature, titleOrIngredients, cuisine, method, coveredDish }

    static func source(title: String, tags: [String] = [], ingredientNames: [String], steps: [String] = []) -> Source {
        layered(Input(title: title, tags: tags, ingredients: ingredientNames, steps: steps), limit: 3).source
    }

    static func pick(_ input: Input, limit: Int) -> [SpriteArt] {
        layered(input, limit: limit).sprites
    }

    /// The generic layers alone, skipping signature dishes. Tests use it to check those layers
    /// with titles that also have a dish sprite ("Apple Pie").
    static func genericSprites(title: String, tags: [String] = [], ingredientNames: [String] = [], steps: [String] = []) -> [SpriteArt] {
        layered(Input(title: title, tags: tags, ingredients: ingredientNames, steps: steps), limit: 3, signatures: false).sprites
    }

    private static func layered(_ input: Input, limit: Int, signatures useSignatures: Bool = true) -> (sprites: [SpriteArt], source: Source) {
        var picked: [SpriteArt] = []
        func add(_ sprite: SpriteArt) {
            if picked.count < limit, !picked.contains(sprite) { picked.append(sprite) }
        }

        let title = normalize(input.title)
        let heading = title + normalize(input.tags.joined(separator: " , "))

        // 1. Title and tags. Segments: the title's main part, anything after "with", then tags.
        let withIndex = [" with ", " served with ", " over ", " on top of ", " and a side of "]
            .compactMap { title.range(of: $0).map { title.distance(from: title.startIndex, to: $0.lowerBound) } }
            .min() ?? Int.max
        func segment(_ position: Int) -> Int {
            position >= title.count ? 2 : (position > withIndex ? 1 : 0)
        }

        // 0. A dish with its own sprite becomes the whole cover. The title's main part beats
        //    "with …", which beats the tags; within a part the dish named last wins
        //    ("Kimchi Fried Rice" is fried rice).
        let signatures = useSignatures ? matches(Indexes.signature, in: heading) : []
        if let best = signatures.min(by: { a, b in
            segment(a.position) != segment(b.position) ? segment(a.position) < segment(b.position) : a.end > b.end
        }) {
            return ([best.rule.sprite], .signature)
        }
        let hits = matches(Indexes.heading, in: heading).sorted { a, b in
            if segment(a.position) != segment(b.position) { return segment(a.position) < segment(b.position) }
            if a.rule.kind != b.rule.kind { return a.rule.kind.rawValue < b.rule.kind.rawValue }
            // The dish is usually named last ("Chicken Noodle *Soup*"); ingredients read in order.
            return a.rule.kind == .dish ? a.position > b.position : a.position < b.position
        }
        hits.forEach { add($0.rule.sprite) }

        // 2. Ingredients: main ones first, staples only if there's room.
        let lines = input.ingredients.map(normalize)
        for rules in [Indexes.ingredient, Indexes.staple] {
            for line in lines {
                for hit in matches(rules, in: line).sorted(by: { $0.position < $1.position }) {
                    add(hit.rule.sprite)
                }
            }
        }
        if !picked.isEmpty { return (picked, .titleOrIngredients) }

        // 3. Cuisine or occasion in the title or tags.
        if let sprite = earliest(Indexes.cuisine, in: heading) { return ([sprite], .cuisine) }

        // 4. Cooking method in the steps.
        if let sprite = earliest(Indexes.method, in: normalize(input.steps.joined(separator: " | "))) {
            return ([sprite], .method)
        }

        // 5. A covered dish fits anything.
        return ([L.cloche], .coveredDish)
    }

    private static func earliest(_ rules: RuleIndex, in text: String) -> SpriteArt? {
        matches(rules, in: text).min { $0.position < $1.position }?.rule.sprite
    }

    struct Hit {
        let rule: Rule
        let position: Int
        let length: Int
        var end: Int { position + length }
    }

    /// Every rule that matches, minus matches inside a longer one ("california roll" is sushi,
    /// not bread; "goat cheese" isn't goat). A dish name never hides a main ingredient inside
    /// it, so "crab cakes" keeps the crab and "fried chicken" keeps the chicken.
    static func matches(_ rules: [Rule], in text: String) -> [Hit] {
        matches(RuleIndex(rules), in: text)
    }

    static func matches(_ index: RuleIndex, in text: String) -> [Hit] {
        let hits = index.firstMatches(in: text).map { Hit(rule: index.rules[$0.rule], position: $0.position, length: $0.length) }
        return hits.filter { hit in
            !hits.contains { other in
                other.length > hit.length && other.position <= hit.position && other.end >= hit.end
                    && !(hit.rule.kind == .ingredient && other.rule.kind == .dish)
            }
        }
    }

    /// Every keyword variant of a rule list in one dictionary, so matching a line costs a few
    /// lookups per word instead of a substring search per keyword variant. Gives exactly what
    /// `firstMatch(of:in:)` gives for each rule.
    struct RuleIndex {
        let rules: [Rule]
        private var lookup: [Substring: [Int]] = [:]
        private var maxWords = 1

        init(_ rules: [Rule]) {
            self.rules = rules
            for (index, rule) in rules.enumerated() {
                for keyword in rule.keywords {
                    for variant in RecipeSpritePicker.variants(of: keyword) {
                        let words = variant.split(separator: " ", omittingEmptySubsequences: false)
                        // A keyword that can't be a single-spaced phrase could never match.
                        guard !words.isEmpty, !words.contains(where: \.isEmpty) else { continue }
                        maxWords = max(maxWords, words.count)
                        let key = Substring(variant)
                        if lookup[key]?.last != index { lookup[key, default: []].append(index) }
                    }
                }
            }
        }

        /// For each matching rule (in rule order): the earliest " variant " position in
        /// characters, and on a tie the longest.
        func firstMatches(in text: String) -> [(rule: Int, position: Int, length: Int)] {
            // Runs of non-space characters, with their character offsets.
            struct Word { let text: Substring; let start: Int; let count: Int; let spaceAfter: Bool }
            var words: [Word] = []
            var offset = 0
            var wordStart: (index: String.Index, offset: Int)?
            var index = text.startIndex
            while index < text.endIndex {
                if text[index] == " " {
                    if let begin = wordStart {
                        words.append(Word(text: text[begin.index..<index], start: begin.offset, count: offset - begin.offset, spaceAfter: true))
                        wordStart = nil
                    }
                } else if wordStart == nil {
                    wordStart = (index, offset)
                }
                offset += 1
                index = text.index(after: index)
            }
            if let begin = wordStart {
                words.append(Word(text: text[begin.index...], start: begin.offset, count: offset - begin.offset, spaceAfter: false))
            }

            var best: [Int: (position: Int, length: Int)] = [:]
            for first in words.indices where words[first].start > 0 { // " variant " needs a space before…
                var last = first
                while last < words.count, last - first < maxWords {
                    // …single spaces inside the phrase…
                    if last > first, words[last].start != words[last - 1].start + words[last - 1].count + 1 { break }
                    // …and a space after it.
                    if words[last].spaceAfter, let ruleIndexes = lookup[text[words[first].text.startIndex..<words[last].text.endIndex]] {
                        let position = words[first].start - 1
                        let length = words[last].start + words[last].count - words[first].start + 2
                        for rule in ruleIndexes {
                            if let current = best[rule],
                               current.position < position || (current.position == position && current.length >= length) { continue }
                            best[rule] = (position, length)
                        }
                    }
                    last += 1
                }
            }
            return best.keys.sorted().map { (rule: $0, position: best[$0]!.position, length: best[$0]!.length) }
        }
    }

    /// Indexes for the rule lists `layered` matches against, built once.
    private enum Indexes {
        static let signature = RuleIndex(signatureRules)
        static let heading = RuleIndex(dishRules + ingredientRules + stapleRules)
        static let ingredient = RuleIndex(ingredientRules)
        static let staple = RuleIndex(stapleRules)
        static let cuisine = RuleIndex(cuisineRules)
        static let method = RuleIndex(methodRules)
    }

    // MARK: Text matching

    /// Lower-cased, accent-free words separated by single spaces, padded with a space at each end.
    static func normalize(_ text: String) -> String {
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: foldingLocale)
            .lowercased()
        let words = folded.components(separatedBy: CharacterSet.lowercaseLetters.inverted).filter { !$0.isEmpty }
        var joined = " " + words.joined(separator: " ") + " "
        // A rewrite can only apply when all its words are present, so most are skipped
        // without a substring search. Same result as trying every rewrite in order.
        var present = Set(words)
        for rewrite in paddedRewrites
        where rewrite.words.allSatisfy(present.contains) && joined.contains(rewrite.phrase) {
            joined = joined.replacingOccurrences(of: rewrite.phrase, with: rewrite.replacement)
            present = Set(joined.split(separator: " ").map(String.init))
        }
        return joined
    }

    private static let foldingLocale = Locale(identifier: "en_US")

    private static let paddedRewrites: [(words: [String], phrase: String, replacement: String)] = rewrites.map { phrase, replacement in
        (phrase.split(separator: " ").map(String.init), " \(phrase) ", " \(replacement) ")
    }

    /// Earliest whole-word (or whole-phrase) match of any keyword, allowing simple plurals;
    /// on a tie, the longest.
    static func firstMatch(of keywords: [String], in text: String) -> (position: Int, length: Int)? {
        var best: (position: Int, length: Int)?
        for keyword in keywords {
            for variant in variants(of: keyword) {
                if let range = text.range(of: " \(variant) ") {
                    let position = text.distance(from: text.startIndex, to: range.lowerBound)
                    let length = variant.count + 2
                    if best == nil || position < best!.position || (position == best!.position && length > best!.length) {
                        best = (position, length)
                    }
                }
            }
        }
        return best
    }

    static func variants(of keyword: String) -> [String] {
        var forms = [keyword, keyword + "s", keyword + "es"]
        if keyword.hasSuffix("y"), let last = keyword.dropLast().last, !"aeiou".contains(last) {
            forms.append(keyword.dropLast() + "ies")
        }
        if keyword.hasSuffix("f") { forms.append(keyword.dropLast() + "ves") }
        if keyword.hasSuffix("fe") { forms.append(keyword.dropLast(2) + "ves") }
        return forms
    }

    // MARK: Cache

    /// Empties the pick cache (tests use it to time cold picks).
    static func clearCache() { cache.removeAllObjects() }

    private final class CacheEntry {
        let input: Input
        let sprites: [SpriteArt]
        init(input: Input, sprites: [SpriteArt]) {
            self.input = input
            self.sprites = sprites
        }
    }

    private static let cache: NSCache<NSNumber, CacheEntry> = {
        let cache = NSCache<NSNumber, CacheEntry>()
        cache.countLimit = 500
        return cache
    }()
}
