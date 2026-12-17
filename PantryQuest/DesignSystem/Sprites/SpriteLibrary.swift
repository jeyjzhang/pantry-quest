import Foundation

/// Every sprite in Pantry Quest. All art is original and drawn on a character grid.
enum SpriteLibrary {
    // MARK: Kitchen

    static let potSteamA = SpriteArt(name: "pot", rows: [
        "...c....c....c..",
        "....c....c....c.",
        "...c....c....c..",
        "................",
        ".......oo.......",
        "....oooooooo....",
        "...osssssssso...",
        "..oooooooooooo..",
        "ooobbbbbbbbbbooo",
        "o.obcbbbbbbbbo.o",
        "ooobbbbbbbbbbooo",
        "..obbbbbbbbbbo..",
        "..oBbbbbbbbbBo..",
        "..oBBBBBBBBBBo..",
        "...oooooooooo...",
        "................",
    ])

    static let potSteamB = SpriteArt(name: "pot", rows: [
        "....c....c....c.",
        "...c....c....c..",
        "....c....c....c.",
        "................",
        ".......oo.......",
        "....oooooooo....",
        "...osssssssso...",
        "..oooooooooooo..",
        "ooobbbbbbbbbbooo",
        "o.obcbbbbbbbbo.o",
        "ooobbbbbbbbbbooo",
        "..obbbbbbbbbbo..",
        "..oBbbbbbbbbBo..",
        "..oBBBBBBBBBBo..",
        "...oooooooooo...",
        "................",
    ])

    static let cookbook = SpriteArt(name: "cookbook", rows: [
        "..oooooooooo..",
        ".omMmmmmmmmmo.",
        ".omMmmmmmmmmo.",
        ".omMmccccmmmo.",
        ".omMmcoocmmmo.",
        ".omMmccccmmmo.",
        ".omMmmmmmmmmo.",
        ".omMmmmmgmmmo.",
        ".omMmmmmmmmmo.",
        ".oMMMMMMMMMMo.",
        ".occcccccccco.",
        "..oooooooooo..",
    ])

    static let jar = SpriteArt(name: "jar", rows: [
        "...oooooo...",
        "...okkkko...",
        "...oooooo...",
        "..occcccco..",
        ".occggggcco.",
        ".ocggggggco.",
        ".ocgggGggco.",
        ".ocggggggco.",
        ".ocgGggggco.",
        ".occggggcco.",
        "..oooooooo..",
        "............",
    ])

    // MARK: Food

    static let carrot = SpriteArt(name: "carrot", rows: [
        "......m.m...",
        ".....mMm....",
        "....oommo...",
        "...oppppo...",
        "..opppPpo...",
        "..oppppPo...",
        "..opPppo....",
        "..opppo.....",
        "..oppo......",
        "..opo.......",
        "..oo........",
        "............",
    ])

    static let bread = SpriteArt(name: "bread", rows: [
        "...oooooooo...",
        "..okkkkkkkko..",
        ".okktkktkktko.",
        "okkkkkkkkkkkko",
        "okkkkkkkkkkkko",
        "oKkkkkkkkkkkKo",
        "oKKkkkkkkkkKKo",
        "oKKKKKKKKKKKKo",
        ".oooooooooooo.",
        "..............",
    ])

    static let tomato = SpriteArt(name: "tomato", rows: [
        ".....mm.....",
        "....mMMm....",
        "..oooMMooo..",
        ".obbbbbbbbo.",
        "obcbbbbbbbbo",
        "obcbbbbbbbbo",
        "obbbbbbbbbbo",
        "obbbbbbbbbBo",
        ".obbbbbbbBo.",
        "..oBBBBBBo..",
        "...oooooo...",
        "............",
    ])

    static let mushroom = SpriteArt(name: "mushroom", rows: [
        "....oooo....",
        "..oobbbboo..",
        ".obbcbbbbbo.",
        "obbcccbbcbbo",
        "obbbcbbbbbbo",
        "oBBBBBBBBBBo",
        ".oooccccooo.",
        "...occcco...",
        "...occtco...",
        "...occcco...",
        "...oooooo...",
        "............",
    ])

    // MARK: Interface

    static let star = SpriteArt(name: "star", rows: [
        ".....o.....",
        "....ogo....",
        "....ogo....",
        "oooogggoooo",
        "oggggcggggo",
        ".ogggggggo.",
        "..ogggggo..",
        "..ogggggo..",
        ".oggo.oggo.",
        ".ogo...ogo.",
        ".oo.....oo.",
    ])

    static let starEmpty = star.recolored(["g": "c"], name: "starEmpty")

    static let bookmark = SpriteArt(name: "bookmark", rows: [
        "ooooooo",
        "opppppo",
        "opppppo",
        "opppppo",
        "opppppo",
        "oppoppo",
        "opo.opo",
        "oo...oo",
    ])

    static let check = SpriteArt(name: "check", rows: [
        ".......oo",
        "......omo",
        ".....omo.",
        "oo..omo..",
        "omoomo...",
        ".ommo....",
        "..oo.....",
    ])

    static let medal = SpriteArt(name: "medal", rows: [
        "oo.....oo",
        "obo...obo",
        ".obo.obo.",
        "..ooooo..",
        ".ogggggo.",
        ".oggcggo.",
        ".ogggGgo.",
        ".ogGGGgo.",
        "..ooooo..",
    ])

    static let sparkle = SpriteArt(name: "sparkle", rows: [
        "...o...",
        "..ogo..",
        ".ogcgo.",
        "ogcccgo",
        ".ogcgo.",
        "..ogo..",
        "...o...",
    ])

    static let plus = SpriteArt(name: "plus", rows: [
        "..ooo..",
        "..oco..",
        "ooocooo",
        "occccco",
        "ooocooo",
        "..oco..",
        "..ooo..",
    ])

    // MARK: Lookup

    /// Sprites a user can pick for a shelf, keyed by `RecipeCollection.iconToken`.
    static let shelfIcons: [SpriteArt] = [potSteamA, cookbook, jar, carrot, bread, tomato, mushroom, star] + ingredientArt + [
        cake, cupcake, cookie, pie, pizza, burger, taco, sushi, riceBowl, dumpling, curry, salad,
        soupBowl, drumstick, steak, apple, strawberry, avocado, croissant, pancakes, iceCream, coffee, wineGlass, cloche,
    ].filter { !ingredientArt.contains($0) }

    static let all: [SpriteArt] = [
        potSteamA, potSteamB, cookbook, jar, carrot, bread, tomato, mushroom,
        star, starEmpty, bookmark, check, medal, sparkle, plus,
    ] + ingredientArt + dishArt + SignatureDishArt.all

    static func named(_ name: String) -> SpriteArt {
        all.first { $0.name == name } ?? potSteamA
    }
}
