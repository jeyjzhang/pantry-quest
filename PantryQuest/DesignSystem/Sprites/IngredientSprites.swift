import Foundation

/// More original 12×12 food sprites, used to build covers for recipes without a photo.
extension SpriteLibrary {
    static let egg = SpriteArt(name: "egg", rows: [
        "............",
        "...oooo.....",
        "..owwwwoo...",
        ".owwwwwwwo..",
        ".owwggwwwwo.",
        "owwgggGwwwo.",
        "owwggGGwwwo.",
        ".owwwwwwwwo.",
        "..owwwwwwo..",
        "...oooooo...",
        "............",
        "............",
    ])

    static let cheese = SpriteArt(name: "cheese", rows: [
        "............",
        "............",
        "........ooo.",
        ".....oooggo.",
        "..oooggggggo",
        ".oggggggGggo",
        "oggGgggggggo",
        "oggggggGgggo",
        "oGGGGGGGGGGo",
        "oooooooooooo",
        "............",
        "............",
    ])

    static let fish = SpriteArt(name: "fish", rows: [
        "............",
        "............",
        "...ooooo...o",
        "..osssssoooo",
        ".ososssssoso",
        "osssssssssso",
        ".oSSSSSSSoSo",
        "..ooooooo..o",
        "............",
        "............",
        "............",
        "............",
    ])

    static let lemon = SpriteArt(name: "lemon", rows: [
        "............",
        ".......mm...",
        "....oooMo...",
        "..oogggggo..",
        ".ogcgggggGo.",
        "oggcgggggGGo",
        "ogggggggggGo",
        "oggggggggGGo",
        ".ogggggGGGo.",
        "..ooGGGGoo..",
        "....oooo....",
        "............",
    ])

    static let chili = SpriteArt(name: "chili", rows: [
        "..........m.",
        ".........mM.",
        "........oMo.",
        ".......obbo.",
        "......obcbo.",
        ".....obcbbo.",
        "....obbbbo..",
        "...obbbbo...",
        "..obbbBo....",
        ".obBBo......",
        ".oooo.......",
        "............",
    ])

    static let leaf = SpriteArt(name: "leaf", rows: [
        "............",
        "......ooo...",
        "....oommmo..",
        "...ommmmmmo.",
        "..ommmMmmmo.",
        ".ommmMmmmmo.",
        ".ommMmmmmo..",
        ".omMmmmmo...",
        ".oMmmmoo....",
        "oMooooo.....",
        "o...........",
        "............",
    ])

    static let noodleBowl = SpriteArt(name: "noodleBowl", rows: [
        "...c...c....",
        "....c...c...",
        "...c...c....",
        "..ogtgtgtgo.",
        "oooooooooooo",
        "obbbbbbbbbbo",
        "obcbbbbbbbbo",
        ".obbbbbbbbo.",
        "..oBBBBBBo..",
        "...oooooo...",
        "............",
        "............",
    ])

    static let cookie = SpriteArt(name: "cookie", rows: [
        "............",
        "...oooooo...",
        "..ottttttoo.",
        ".ottKttttto.",
        "otttttttKtto",
        "ottKttttttto",
        "otttttKtttto",
        "otKttttttKto",
        ".otttttttto.",
        "..oottttoo..",
        "....oooo....",
        "............",
    ])

    static let ingredientArt: [SpriteArt] = [egg, cheese, fish, lemon, chili, leaf, noodleBowl, cookie]
}
