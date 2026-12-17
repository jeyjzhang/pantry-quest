import SwiftUI

/// An original pixel-art sprite described as rows of palette characters.
/// `.` is transparent; every other character maps through `SpritePalette`.
struct SpriteArt: Hashable {
    let name: String
    let rows: [String]

    /// Rows use only ASCII palette letters, so the UTF-8 count is the pixel count (O(1)).
    var width: Int { rows.first?.utf8.count ?? 0 }
    var height: Int { rows.count }

    /// True when every row is the same length (checked by unit tests).
    var isRectangular: Bool {
        let w = width
        return rows.allSatisfy { $0.count == w && $0.utf8.count == w }
    }

    /// Returns a copy with some palette characters swapped, e.g. an empty star.
    func recolored(_ mapping: [Character: Character], name: String? = nil) -> SpriteArt {
        SpriteArt(
            name: name ?? self.name,
            rows: rows.map { String($0.map { mapping[$0] ?? $0 }) }
        )
    }
}

/// Fixed colors for sprite art. Sprites keep their colors in dark mode, like
/// game items do; the panels behind them adapt instead.
enum SpritePalette {
    static func color(for key: Character) -> Color? {
        switch key {
        case "o": Color(hex: 0x3B2418) // outline cocoa
        case "c": Color(hex: 0xFFF6E0) // cream
        case "w": Color(hex: 0xFFFFFF)
        case "p": Color(hex: 0xD9792B) // pumpkin
        case "P": Color(hex: 0xA85A1F)
        case "g": Color(hex: 0xE8B84A) // gold
        case "G": Color(hex: 0xB88A2A)
        case "m": Color(hex: 0x6B8E4E) // moss
        case "M": Color(hex: 0x4A6636)
        case "b": Color(hex: 0xA8434F) // berry
        case "B": Color(hex: 0x7A2E38)
        case "k": Color(hex: 0x8B5A3C) // crust brown
        case "K": Color(hex: 0x5E3B26)
        case "t": Color(hex: 0xD9A866) // tan
        case "s": Color(hex: 0x8C8C9A) // steel
        case "S": Color(hex: 0x5A5A66)
        case "l": Color(hex: 0x9DBF6A) // fresh green
        case "y": Color(hex: 0xF5DE7A) // butter yellow
        case "r": Color(hex: 0xEB9A8E) // salmon pink
        case "R": Color(hex: 0xC9615E)
        case "v": Color(hex: 0x6E4A7E) // plum
        case "u": Color(hex: 0x7D9CB8) // dusk blue
        default: nil
        }
    }
}

/// Renders a `SpriteArt` with crisp square pixels.
///
/// Pass a `label` when the sprite carries meaning; without one it is hidden
/// from VoiceOver as decoration.
struct PixelSprite: View {
    let art: SpriteArt
    var pixelSize: CGFloat = PQMetrics.pixel
    var label: String?

    init(_ art: SpriteArt, pixelSize: CGFloat = PQMetrics.pixel, label: String? = nil) {
        self.art = art
        self.pixelSize = pixelSize
        self.label = label
    }

    var body: some View {
        let layers = SpriteLayers.layers(for: art)
        let scale = CGAffineTransform(scaleX: pixelSize, y: pixelSize)
        Canvas(rendersAsynchronously: false) { context, _ in
            for layer in layers {
                context.fill(layer.path.applying(scale), with: .color(layer.color))
            }
        }
        .frame(width: CGFloat(art.width) * pixelSize, height: CGFloat(art.height) * pixelSize)
        .accessibilityHidden(label == nil)
        .accessibilityLabel(label ?? "")
        .accessibilityAddTraits(label == nil ? [] : .isImage)
    }
}

/// Each sprite's pixels merged into one unit-scale path per colour, built once per
/// sprite and scaled when drawn, so a redraw doesn't walk every character again.
enum SpriteLayers {
    struct Layer {
        let color: Color
        let path: Path
    }

    /// Main-thread only (sprites are drawn there); keyed by the whole sprite, since
    /// recoloured copies can share a name.
    @MainActor
    static func layers(for art: SpriteArt) -> [Layer] {
        if let cached = cache[art] { return cached }
        let built = build(art)
        cache[art] = built
        return built
    }

    static func build(_ art: SpriteArt) -> [Layer] {
        var paths: [UInt8: Path] = [:]
        var order: [UInt8] = []
        for (y, row) in art.rows.enumerated() {
            for (x, key) in row.utf8.enumerated() where key != UInt8(ascii: ".") {
                if paths[key] == nil { order.append(key) }
                paths[key, default: Path()].addRect(CGRect(x: x, y: y, width: 1, height: 1))
            }
        }
        return order.compactMap { key in
            guard let color = SpritePalette.color(for: Character(Unicode.Scalar(key))), let path = paths[key] else { return nil }
            return Layer(color: color, path: path)
        }
    }

    @MainActor private static var cache: [SpriteArt: [Layer]] = [:]
}
