import Foundation

/// The big food set: produce, proteins, pantry, dishes from many cuisines,
/// bakes, drinks and cooking methods. Every sprite is original, 12×12.
extension SpriteLibrary {
    // MARK: Produce

    static let garlic = SpriteArt(name: "garlic", rows: [
        "......m.....",
        ".....mM.....",
        ".....oo.....",
        "....occo....",
        "...occwco...",
        "..occwccco..",
        ".occwcctcco.",
        ".ocwcctccco.",
        ".occcctccco.",
        "..ottcctto..",
        "...oooooo...",
        "....t..t....",
    ])

    static let onion = SpriteArt(name: "onion", rows: [
        "......o.....",
        ".....oro....",
        ".....ovo....",
        "....ovvvo...",
        "...ovrvvvo..",
        "..ovrvvvvvo.",
        "..ovrvvvvvo.",
        "..ovvvvvvvo.",
        "...ovvvvvo..",
        "....ooooo...",
        ".....t.t....",
        "............",
    ])

    static let potato = SpriteArt(name: "potato", rows: [
        "............",
        "............",
        "...oooooo...",
        "..otttttto..",
        ".ottcttktto.",
        "otttttttttko",
        "otktttttttto",
        "ottttttkttko",
        ".okttttttko.",
        "..okkkkkko..",
        "...oooooo...",
        "............",
    ])

    static let corn = SpriteArt(name: "corn", rows: [
        "......oo....",
        ".....oyyo...",
        "....oyGyyo..",
        "...oyyyGyo..",
        "..oyGyyyyo..",
        "..oyyyGyo...",
        ".omyyGyyo...",
        ".omMyyyo....",
        "omMmoyo.....",
        "oMmmoo......",
        "omMo........",
        ".oo.........",
    ])

    static let broccoli = SpriteArt(name: "broccoli", rows: [
        "...oooo.....",
        "..ommMmoo...",
        ".ommmmmmmo..",
        "ommMmmmMmmo.",
        "ommmmMmmmmo.",
        ".oMmmmmmMo..",
        "..oooloooo..",
        "....olo.....",
        "....ollo....",
        "....ollo....",
        "....oooo....",
        "............",
    ])

    static let avocado = SpriteArt(name: "avocado", rows: [
        "....oooo....",
        "...oMMMMo...",
        "..oMllllMo..",
        "..oMlyylMo..",
        ".oMlykkylMo.",
        ".oMykkkKyMo.",
        ".oMykkKKyMo.",
        ".oMyykKyyMo.",
        ".oMlyyyylMo.",
        "..oMllllMo..",
        "...oMMMMo...",
        "....oooo....",
    ])

    static let bellPepper = SpriteArt(name: "bellPepper", rows: [
        ".....oo.....",
        ".....oMo....",
        "..ooomMooo..",
        ".ommmmmmmmo.",
        "omlmmmmmmmMo",
        "omlmmmmmmmMo",
        "omlmmMmmmmMo",
        "ommmmMmmmmMo",
        ".ommmmmmmMo.",
        "..oMMoMMMo..",
        "...oo.ooo...",
        "............",
    ])

    static let eggplant = SpriteArt(name: "eggplant", rows: [
        "..mm........",
        ".mMMo.......",
        "..oMvo......",
        "...ovvo.....",
        "...ovrvvo...",
        "...ovrvvvo..",
        "....ovrvvvo.",
        "....ovvvvvo.",
        ".....ovvvvo.",
        "......ovvvo.",
        ".......ooo..",
        "............",
    ])

    static let apple = SpriteArt(name: "apple", rows: [
        "......km....",
        ".....kmmm...",
        "..ooookooo..",
        ".obbbbobbbo.",
        "obcbbbbbbbbo",
        "obcbbbbbbbbo",
        "obbbbbbbbbbo",
        "obbbbbbbbbBo",
        ".obbbbbbbBo.",
        ".obBbbbbBBo.",
        "..ooBBBBoo..",
        "....oooo....",
    ])

    static let banana = SpriteArt(name: "banana", rows: [
        "..........ko",
        ".........oyo",
        "........oyyo",
        ".......oyyGo",
        "......oyyyGo",
        "....ooyyyGo.",
        "..ooyyyyGGo.",
        "ooyyyyyGGo..",
        "oGyyyGGGo...",
        ".oGGGGoo....",
        "..oooo......",
        "............",
    ])

    static let strawberry = SpriteArt(name: "strawberry", rows: [
        "...m.mm.m...",
        "....mMMm....",
        "..oomMMmoo..",
        ".obbbbbbbbo.",
        ".obcbybbybo.",
        ".obybbbbbbo.",
        "..obbybybo..",
        "..obbbbbBo..",
        "...obybBo...",
        "....oBBo....",
        ".....oo.....",
        "............",
    ])

    static let berries = SpriteArt(name: "berries", rows: [
        "............",
        "..oooo......",
        ".ouuuuo.....",
        "oucuuuuo....",
        "ouuuuuuooo..",
        "ouuuuuouuuo.",
        ".ouuuuoucuuo",
        "..ooooouuuuo",
        "..ouuuouuuuo",
        ".oucuuuouuo.",
        ".ouuuuuooo..",
        "..ooooo.....",
    ])

    static let cherries = SpriteArt(name: "cherries", rows: [
        "............",
        ".....kkMm...",
        "....k..k....",
        "...k....k...",
        "...k.....k..",
        "..k......k..",
        ".ooo....ooo.",
        "obcbo..obcbo",
        "obbbo..obbbo",
        "oBbBo..oBbBo",
        ".ooo....ooo.",
        "............",
    ])

    static let grapes = SpriteArt(name: "grapes", rows: [
        "......k.....",
        ".....kmm....",
        "...oooooo...",
        "..ovrvvrvo..",
        ".ovvvovvvvo.",
        ".orvvvrvvro.",
        "..ovvovvrvo.",
        "..orvvvvvo..",
        "...ovvrvo...",
        "....ovvo....",
        ".....oo.....",
        "............",
    ])

    static let orange = SpriteArt(name: "orange", rows: [
        "............",
        ".....mm.....",
        "...oooMooo..",
        "..opppppppo.",
        ".opcppppppPo",
        ".opcppppppPo",
        ".oppppppppPo",
        ".opppppppPPo",
        ".oppppppPPPo",
        "..oppPPPPo..",
        "...oooooo...",
        "............",
    ])

    static let pumpkin = SpriteArt(name: "pumpkin", rows: [
        "............",
        "......kk....",
        ".....kk.....",
        "..ooooooooo.",
        ".oppPpppPppo",
        "oppcPpppPppo",
        "opcpPpppPppo",
        "opppPpppPppo",
        "oPppPpppPpPo",
        ".oPPPPPPPPo.",
        "..oooooooo..",
        "............",
    ])

    // MARK: Proteins

    static let drumstick = SpriteArt(name: "drumstick", rows: [
        "....oooo....",
        "...okkkko...",
        "..okktkkko..",
        ".okktkkkkko.",
        ".okkkkkkKko.",
        ".okkkkkKKo..",
        "..okkKKKo...",
        "....oocoo...",
        ".....oco....",
        "....occco...",
        "...occocco..",
        "....oo.oo...",
    ])

    static let steak = SpriteArt(name: "steak", rows: [
        "............",
        "............",
        "...ooooo....",
        "..okkkkkooo.",
        ".okKkkKkkkco",
        "okkkKkkKkkco",
        "okKkkKkkKkco",
        "okkKkkKkkcco",
        ".okkKkkkcco.",
        "..ooccccoo..",
        "....oooo....",
        "............",
    ])

    static let bacon = SpriteArt(name: "bacon", rows: [
        "............",
        "............",
        "............",
        "ooo...ooo...",
        "oRRoooRRRooo",
        "occRRRcccRRo",
        "orrcccrrrcco",
        "occrrrcccrro",
        "oRRcccRRRcco",
        "oooRRRoooRRo",
        "...ooo...ooo",
        "............",
    ])

    static let sausage = SpriteArt(name: "sausage", rows: [
        "............",
        "............",
        "............",
        "............",
        "..oooooooo..",
        ".okkttkkkKo.",
        "okkkkkkkkKKo",
        "oKkkkkkkkKKo",
        ".oKKKKKKKKo.",
        "..oooooooo..",
        "............",
        "............",
    ])

    static let shrimp = SpriteArt(name: "shrimp", rows: [
        "............",
        "....ooooo...",
        "...orrrrRo..",
        "..orrcrrrRo.",
        ".orRo...orRo",
        ".orRo....oRo",
        ".orrRo...oo.",
        "..orrRoo....",
        "...orrRRoo..",
        "....ooRRrRo.",
        ".......orro.",
        "........oo..",
    ])

    static let tofu = SpriteArt(name: "tofu", rows: [
        "............",
        "............",
        "...ooooooooo",
        "..owwwwwwwto",
        ".owwwwwwwtto",
        "oooooooootto",
        "occcccccotto",
        "occcccccotto",
        "occcccccotto",
        "occcccccoto.",
        "occcccccoo..",
        "ooooooooo...",
    ])

    static let beans = SpriteArt(name: "beans", rows: [
        "............",
        "............",
        "............",
        "....oooo....",
        "..oobRbRoo..",
        ".obRbcbRbbo.",
        "oRbbRbbRbRbo",
        "oooooooooooo",
        "occcccccccco",
        "ommmmmmmmmmo",
        ".occcccccco.",
        "..oooooooo..",
    ])

    // MARK: Pantry

    static let butter = SpriteArt(name: "butter", rows: [
        "............",
        "............",
        "............",
        "....oooooooo",
        "...oyyyyyywo",
        "..oyyyyyywGo",
        ".oooooooooGo",
        ".oyyyyyyyoGo",
        ".oyyyyyyyoo.",
        ".ooooooooo..",
        "osssssssssso",
        ".oooooooooo.",
    ])

    static let milk = SpriteArt(name: "milk", rows: [
        ".....oo.....",
        "....owwo....",
        "...owwwwo...",
        "..oooooooo..",
        "..owwwwwwo..",
        "..ouuuuuuo..",
        "..ouwwwwuo..",
        "..ouuuuuuo..",
        "..owwwwwwo..",
        "..owwwwwso..",
        "..oooooooo..",
        "............",
    ])

    static let peanut = SpriteArt(name: "peanut", rows: [
        "............",
        "......oooo..",
        ".....otctto.",
        ".....otttKo.",
        "....otttKo..",
        "...otKKKo...",
        "..otttto....",
        ".otctttKo...",
        ".otttttKo...",
        ".oKtttKKo...",
        "..oKKKKo....",
        "...oooo.....",
    ])

    static let chocolateBar = SpriteArt(name: "chocolateBar", rows: [
        "............",
        "............",
        ".oooooooooo.",
        ".okkokkokko.",
        ".oKKoKKoKKo.",
        ".oooooooooo.",
        ".okkokkokko.",
        ".oKKoKKoKKo.",
        ".oooooooooo.",
        ".obbbbbbbbo.",
        ".obcbbbbbbo.",
        ".oooooooooo.",
    ])

    static let sauceBottle = SpriteArt(name: "sauceBottle", rows: [
        "....oooo....",
        "....obbo....",
        "....oooo....",
        "....oKKo....",
        "...oKKKKo...",
        "..oKKKKKKo..",
        "..occcccco..",
        "..ocbbbbco..",
        "..occcccco..",
        "..oKKKKKKo..",
        "..oKKKKKKo..",
        "..oooooooo..",
    ])

    static let oilBottle = sauceBottle.recolored(["K": "y", "b": "m"], name: "oilBottle")

    // MARK: Dishes

    static let riceBowl = SpriteArt(name: "riceBowl", rows: [
        "..c....c....",
        "...c....c...",
        "..c....c....",
        "....oooo....",
        "..oowwwwoo..",
        ".owwcwwwcwo.",
        "owwwwwcwwwwo",
        "oooooooooooo",
        "occcccccccco",
        "ouuuuuuuuuuo",
        ".occcccccco.",
        "..oooooooo..",
    ])

    static let porridge = SpriteArt(name: "porridge", rows: [
        "............",
        "............",
        "............",
        "....oooo....",
        "..ooutbuoo..",
        ".ottttuttbo.",
        "otctttttttto",
        "oooooooooooo",
        "occcccccccco",
        "oppppppppppo",
        ".occcccccco.",
        "..oooooooo..",
    ])

    static let soupBowl = SpriteArt(name: "soupBowl", rows: [
        ".........oo.",
        "..c..c..oso.",
        "...c..coso..",
        "......oso...",
        ".....oso....",
        ".oppppcpppo.",
        "oppppppppppo",
        "oooooooooooo",
        "occcccccccco",
        "ouuuuuuuuuuo",
        ".occcccccco.",
        "..oooooooo..",
    ])

    static let salad = SpriteArt(name: "salad", rows: [
        "............",
        "....ooo.....",
        "..oolmloo...",
        ".olmmlbmlo..",
        "olmlbbmlmloo",
        "omllmlmmlmlo",
        "olmyllmlbmlo",
        "oooooooooooo",
        "okkkkkkkkkko",
        "otttttttttto",
        ".okkkkkkkko.",
        "..oooooooo..",
    ])

    static let curry = SpriteArt(name: "curry", rows: [
        "..c....c....",
        "...c....c...",
        "..c....c....",
        "............",
        "...oooooo...",
        ".oowwwpppoo.",
        "owwcwwpmPppo",
        "oooooooooooo",
        "occcccccccco",
        "oggggggggggo",
        ".occcccccco.",
        "..oooooooo..",
    ])

    static let pizza = SpriteArt(name: "pizza", rows: [
        "oooooooooooo",
        "okkkkkkkkkko",
        ".obbgggggGo.",
        ".obbggbbggo.",
        "..oggbbggo..",
        "..ogggggGo..",
        "...obbggo...",
        "...obbgGo...",
        "....oggo....",
        "....ogGo....",
        ".....oo.....",
        "............",
    ])

    static let burger = SpriteArt(name: "burger", rows: [
        "............",
        "...oooooo...",
        "..ottwttto..",
        ".otwttttwto.",
        "otttttttttto",
        "ollllllllllo",
        "oyyyyyyyyyyo",
        "oKKKKKKKKKKo",
        "oKkKKkKKkKKo",
        "otttttttttto",
        ".oGGGGGGGGo.",
        "..oooooooo..",
    ])

    static let sandwich = SpriteArt(name: "sandwich", rows: [
        "............",
        "............",
        ".oooooooooo.",
        "otttttttttto",
        "otccccccccto",
        "ollllllllllo",
        "orrrrrrrrrro",
        "oyyyyyyyyyyo",
        "otccccccccto",
        "otttttttttto",
        ".oooooooooo.",
        "............",
    ])

    static let taco = SpriteArt(name: "taco", rows: [
        "............",
        "............",
        "............",
        "..olbllblo..",
        ".olKlbKlKlo.",
        "oggKbllKbggo",
        "ogggggggggGo",
        "ogggggggggGo",
        ".ogggggggGo.",
        "..oGGGGGGo..",
        "...oooooo...",
        "............",
    ])

    static let burrito = SpriteArt(name: "burrito", rows: [
        "............",
        "............",
        "............",
        "............",
        ".oooooooooo.",
        "osSsttttttbo",
        "osssttctttlo",
        "oSssttttttyo",
        "osssttttttKo",
        ".oooooooooo.",
        "............",
        "............",
    ])

    static let sushi = SpriteArt(name: "sushi", rows: [
        "............",
        "............",
        "............",
        "...oooooo...",
        ".oorrrrrroo.",
        "orrcrrrrrrRo",
        "oRrrrrrrRRRo",
        "oowwwwwwwwoo",
        "owwwwwwwwwwo",
        "owwwcwwwcwwo",
        ".oooooooooo.",
        "............",
    ])

    static let onigiri = SpriteArt(name: "onigiri", rows: [
        ".....oo.....",
        "....owwo....",
        "...owwwwo...",
        "...owcwwo...",
        "..owwwwwwo..",
        "..owwwwwwo..",
        ".owwwwwwwwo.",
        ".owwMMMMwwo.",
        "owwwMMMMwwwo",
        "owwwMMMMwwwo",
        "oooooooooooo",
        "............",
    ])

    static let dumpling = SpriteArt(name: "dumpling", rows: [
        "....c...c...",
        "...c...c....",
        "....c...c...",
        "....oooo....",
        "..ootctcoo..",
        ".occtctccco.",
        "occcccccccco",
        "occcccccccto",
        "otccccccctto",
        ".otttttttto.",
        "..oooooooo..",
        "............",
    ])

    static let bao = SpriteArt(name: "bao", rows: [
        "............",
        "............",
        ".....oo.....",
        "...oowwoo...",
        "..owcwwcwo..",
        ".owwwwwwwwo.",
        "owwcwwwwwwwo",
        "owwwwwwwwwco",
        "occwwwwwwcco",
        ".occcccccco.",
        "okkkkkkkkkko",
        ".oooooooooo.",
    ])

    static let skewer = SpriteArt(name: "skewer", rows: [
        ".....S......",
        "...ooSoo....",
        "..okKkkko...",
        "..oKkKkKo...",
        "..ooooooo...",
        "..ollmllo...",
        "..olmllmo...",
        "..ooooooo...",
        "..obbcbbo...",
        "..oBbbbBo...",
        "...ooSoo....",
        ".....S......",
    ])

    static let hotDog = SpriteArt(name: "hotDog", rows: [
        "............",
        "............",
        "............",
        "............",
        ".oooooooooo.",
        "oRgRRgRRgRRo",
        "otRRRRRRRRto",
        "otttttttttto",
        "otttttttttto",
        ".oGGGGGGGGo.",
        "..oooooooo..",
        "............",
    ])

    static let spaghetti = SpriteArt(name: "spaghetti", rows: [
        "............",
        "............",
        "....oooo....",
        "...oKkKKo...",
        "..ogbbbbgo..",
        ".oggbgbgggo.",
        "oggGggggGggo",
        "ogGgggGgggGo",
        "oooooooooooo",
        "occcccccccco",
        ".oooooooooo.",
        "............",
    ])

    static let wok = SpriteArt(name: "wok", rows: [
        "............",
        "............",
        "............",
        "..c..c......",
        "...c..c.....",
        "..olpbmlo...",
        "oSSSSSSSSoKK",
        ".oSssssSSo..",
        "..oSSSSSo...",
        "...ooooo....",
        "............",
        "............",
    ])

    // MARK: Bakes & sweets

    static let cake = SpriteArt(name: "cake", rows: [
        ".....oo.....",
        "....obbo....",
        ".....oo.....",
        ".oooooooooo.",
        "owwwwwwwwwwo",
        "owwrwwrwwrwo",
        "orrrrrrrrrro",
        "oyyyyyyyyyyo",
        "orrrrrrrrrro",
        "oRRRRRRRRRRo",
        "occcccccccco",
        ".oooooooooo.",
    ])

    static let cupcake = SpriteArt(name: "cupcake", rows: [
        ".....oo.....",
        "....obbo....",
        "...oowwoo...",
        "..owwrwwwo..",
        ".owwwwwrwwo.",
        ".orwwwwwwro.",
        "oooooooooooo",
        "optptptptpPo",
        ".optptptpPo.",
        ".optptptpPo.",
        "..oooooooo..",
        "............",
    ])

    static let pie = SpriteArt(name: "pie", rows: [
        "............",
        "............",
        "............",
        "...oooooo...",
        ".ootbtbtboo.",
        "otttttttttto",
        "otbtbtbtbtbo",
        "otttttttttto",
        "oKkkkkkkkkKo",
        ".oKKKKKKKKo.",
        "..oooooooo..",
        "............",
    ])

    static let donut = SpriteArt(name: "donut", rows: [
        "............",
        "...oooooo...",
        ".oorrrrrroo.",
        "orrwrrurrgro",
        "orurroorrwro",
        "orrro..orrro",
        "otrro..orrto",
        "ottrroorrtto",
        ".otttttttto.",
        "..oooooooo..",
        "............",
        "............",
    ])

    static let croissant = SpriteArt(name: "croissant", rows: [
        "............",
        "............",
        "............",
        "............",
        "...oooooo...",
        "..ogGgGgGo..",
        ".ogGgGgGgGo.",
        "ogGgGgGgGgGo",
        "oGgo....ogGo",
        ".oo......oo.",
        "............",
        "............",
    ])

    static let pancakes = SpriteArt(name: "pancakes", rows: [
        "............",
        "............",
        ".....oo.....",
        "....oyyo....",
        ".oooooooooo.",
        "oGGGGGGGGGGo",
        "otGtttGtttto",
        "okkkkkkkkkko",
        "otttttttttto",
        "okkkkkkkkkko",
        "occcccccccco",
        ".oooooooooo.",
    ])

    static let waffle = SpriteArt(name: "waffle", rows: [
        "............",
        ".oooooooooo.",
        "oGGGGGGGGGGo",
        "oGggGggGggGo",
        "oGggGggGggGo",
        "oGGGGGGGGGGo",
        "oGggGggGggGo",
        "oGggGggGggGo",
        "oGGGGGGGGGGo",
        ".oooooooooo.",
        "............",
        "............",
    ])

    static let muffin = SpriteArt(name: "muffin", rows: [
        "............",
        "............",
        "...oooooo...",
        ".ookkukkkoo.",
        "okkukkkkukko",
        "okkkkkukkkko",
        "oooooooooooo",
        ".octctctcto.",
        ".octctctcto.",
        "..octctcto..",
        "..oooooooo..",
        "............",
    ])

    static let iceCream = SpriteArt(name: "iceCream", rows: [
        "....oooo....",
        "...orrrro...",
        "..orwrrrro..",
        "..orrrrrRo..",
        "..oRrRrRRo..",
        "..oooooooo..",
        "...ogtgto...",
        "...otgtgo...",
        "....ogto....",
        "....otgo....",
        ".....oo.....",
        "............",
    ])

    static let pudding = SpriteArt(name: "pudding", rows: [
        "............",
        "............",
        "............",
        "....oooo....",
        "...oKKKKo...",
        "..oKKGGKKo..",
        "..oyGyyGyo..",
        ".oyyyyyyyyo.",
        ".oyyyyyyyGo.",
        "occcccccccco",
        ".oooooooooo.",
        "............",
    ])

    // MARK: Drinks

    static let coffee = SpriteArt(name: "coffee", rows: [
        "...c..c.....",
        "....c..c....",
        "...c..c.....",
        ".oooooooo...",
        ".oKKKKKKo...",
        ".occccccooo.",
        ".ouuuuuuoco.",
        ".occccccoco.",
        ".occccccooo.",
        ".occccccco..",
        ".oooooooo...",
        "............",
    ])

    static let tea = SpriteArt(name: "tea", rows: [
        "...c...c....",
        "....c...c...",
        "...c...c....",
        "............",
        ".oooooooo...",
        ".oGGGGGGooo.",
        ".owwwwwwo.o.",
        ".owwwwwwo.o.",
        "..owwwwwoo..",
        "oooooooooooo",
        ".occcccccco.",
        "..oooooooo..",
    ])

    static let smoothie = SpriteArt(name: "smoothie", rows: [
        "........uu..",
        ".......uu...",
        "..ooooouoo..",
        "..owrrurro..",
        "..owrurrro..",
        "..owrrrrro..",
        "..orrrrrro..",
        "..orrrrrRo..",
        "...orrrRo...",
        "...orrRRo...",
        "...oooooo...",
        "............",
    ])

    static let wineGlass = SpriteArt(name: "wineGlass", rows: [
        "............",
        "..oooooooo..",
        "..oc....co..",
        "..obbbbbbo..",
        "..oBbbbbBo..",
        "...oBBBBo...",
        "....oooo....",
        ".....oo.....",
        ".....oo.....",
        ".....oo.....",
        "...oooooo...",
        "............",
    ])

    // MARK: Cooking methods & the covered dish

    static let fryingPan = SpriteArt(name: "fryingPan", rows: [
        "............",
        "............",
        "............",
        "............",
        "..c.c.c.....",
        "...c.c.c....",
        ".ooooooo....",
        "oSptkmtSo...",
        "oSkpttmSoKKK",
        ".oSSSSSo....",
        "..ooooo.....",
        "............",
    ])

    static let sheetPan = SpriteArt(name: "sheetPan", rows: [
        "............",
        "............",
        "............",
        "............",
        "............",
        "..ooo...ooo.",
        ".otcto.otcto",
        ".okkko.okkko",
        "oooooooooooo",
        "osssssssssso",
        "oSSSSSSSSSSo",
        ".oooooooooo.",
    ])

    static let mixingBowl = SpriteArt(name: "mixingBowl", rows: [
        "............",
        "..........k.",
        ".........k..",
        "........k...",
        ".......k....",
        "oooooookoooo",
        "oyyytyykyyyo",
        "occcccccccco",
        "ouuuuuuuuuuo",
        ".occcccccco.",
        "..oooooooo..",
        "............",
    ])

    /// A covered dish: the cover for a recipe nothing else describes.
    static let cloche = SpriteArt(name: "cloche", rows: [
        "............",
        ".....oo.....",
        "....osso....",
        "...oooooo...",
        "..oswsssso..",
        ".oswsssssso.",
        ".osssssssSo.",
        "osssssssssSo",
        "oSSSSSSSSSSo",
        "oooooooooooo",
        "occcccccccco",
        ".oooooooooo.",
    ])

    static let dishArt: [SpriteArt] = [
        garlic, onion, potato, corn, broccoli, avocado, bellPepper, eggplant,
        apple, banana, strawberry, berries, cherries, grapes, orange, pumpkin,
        drumstick, steak, bacon, sausage, shrimp, tofu, beans,
        butter, milk, peanut, chocolateBar, sauceBottle, oilBottle,
        riceBowl, porridge, soupBowl, salad, curry, pizza, burger, sandwich, taco, burrito,
        sushi, onigiri, dumpling, bao, skewer, hotDog, spaghetti, wok,
        cake, cupcake, pie, donut, croissant, pancakes, waffle, muffin, iceCream, pudding,
        coffee, tea, smoothie, wineGlass,
        fryingPan, sheetPan, mixingBowl, cloche,
    ]
}
