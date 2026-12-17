import SwiftUI
import UIKit

/// Palette as dynamic `UIColor`s (also used for UIKit appearance proxies).
enum PQUIColor {
    static let background = UIColor.pq(light: 0xF4E4C1, dark: 0x231915)
    static let surface = UIColor.pq(light: 0xFBF1D9, dark: 0x3A2C23)
    static let surfaceSunken = UIColor.pq(light: 0xE9D4A7, dark: 0x2C2019)
    static let ink = UIColor.pq(light: 0x3B2418, dark: 0xF6E7C8)
    static let inkMuted = UIColor.pq(light: 0x6E4F3A, dark: 0xCDB594)
    static let outline = UIColor.pq(light: 0x3B2418, dark: 0x0E0806)

    static let moss = UIColor.pq(light: 0x6B8E4E, dark: 0x86AD63)
    static let pumpkin = UIColor.pq(light: 0xD9792B, dark: 0xE8914A)
    static let berry = UIColor.pq(light: 0xA8434F, dark: 0xCF6B76)
    static let gold = UIColor.pq(light: 0xE8B84A, dark: 0xF0C960)
    static let cocoa = UIColor.pq(light: 0x8B5A3C, dark: 0xB88060)

    /// Dark text that reads on every accent fill except berry in light mode.
    static let onAccent = UIColor.pq(light: 0x2A170E, dark: 0x2A170E)
    /// Text on berry/cocoa: cream in light mode, dark in dark mode (both fills lighten).
    static let onBerry = UIColor.pq(light: 0xFFF6E0, dark: 0x2A170E)
    static let onCocoa = UIColor.pq(light: 0xFFF6E0, dark: 0x2A170E)
    /// Filled progress blocks: darker than moss in light mode so they reach 3:1 against slots.
    static let progressFill = UIColor.pq(light: 0x55763B, dark: 0x86AD63)
    /// Selected tab icon: darker than pumpkin in light mode so it reaches 3:1 on the tab bar.
    static let selectedTab = UIColor.pq(light: 0xB35C1A, dark: 0xE8914A)
}

/// Semantic colors for the cozy pixel-art design system.
enum PQColor {
    static let background = Color(uiColor: PQUIColor.background)
    static let surface = Color(uiColor: PQUIColor.surface)
    static let surfaceSunken = Color(uiColor: PQUIColor.surfaceSunken)
    static let ink = Color(uiColor: PQUIColor.ink)
    static let inkMuted = Color(uiColor: PQUIColor.inkMuted)
    static let outline = Color(uiColor: PQUIColor.outline)

    static let moss = Color(uiColor: PQUIColor.moss)
    static let pumpkin = Color(uiColor: PQUIColor.pumpkin)
    static let berry = Color(uiColor: PQUIColor.berry)
    static let gold = Color(uiColor: PQUIColor.gold)
    static let cocoa = Color(uiColor: PQUIColor.cocoa)
    static let progressFill = Color(uiColor: PQUIColor.progressFill)

    static let onAccent = Color(uiColor: PQUIColor.onAccent)
    static let onBerry = Color(uiColor: PQUIColor.onBerry)
    static let onCocoa = Color(uiColor: PQUIColor.onCocoa)

    /// One-pixel bevel highlight along the top inside edge of panels.
    static let highlight = Color(uiColor: .pq(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.45, darkAlpha: 0.08))
    /// Inner shadow of inventory slots.
    static let slotShade = Color(uiColor: .pq(light: 0x3B2418, dark: 0x000000, lightAlpha: 0.22, darkAlpha: 0.45))
    static let slotFill = Color(uiColor: .pq(light: 0xE2C995, dark: 0x2A1E17))
    /// Tiny specks that make the parchment feel like paper.
    static let paperFleck = Color(uiColor: .pq(light: 0x8B5A3C, dark: 0xF4E4C1, lightAlpha: 0.07, darkAlpha: 0.04))
}

/// Accent families used for tabs, shelves and badges. Raw values are stored
/// on `RecipeCollection.colorToken`.
enum PQAccent: String, CaseIterable, Identifiable {
    case moss, pumpkin, berry, gold, cocoa

    var id: String { rawValue }

    init(token: String) {
        self = PQAccent(rawValue: token) ?? .moss
    }

    var fill: Color {
        switch self {
        case .moss: PQColor.moss
        case .pumpkin: PQColor.pumpkin
        case .berry: PQColor.berry
        case .gold: PQColor.gold
        case .cocoa: PQColor.cocoa
        }
    }

    /// Text/icon color that meets contrast on `fill`.
    var onFill: Color {
        switch self {
        case .berry: PQColor.onBerry
        case .cocoa: PQColor.onCocoa
        case .moss, .pumpkin, .gold: PQColor.onAccent
        }
    }

    /// A soft wash of the accent for backgrounds behind normal ink text.
    var wash: Color { fill.opacity(0.28) }

    var displayName: String {
        switch self {
        case .moss: "Moss"
        case .pumpkin: "Pumpkin"
        case .berry: "Berry"
        case .gold: "Gold"
        case .cocoa: "Cocoa"
        }
    }
}

extension UIColor {
    static func pq(light: UInt32, dark: UInt32, lightAlpha: CGFloat = 1, darkAlpha: CGFloat = 1) -> UIColor {
        UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(hex: dark, alpha: darkAlpha)
                : UIColor(hex: light, alpha: lightAlpha)
        }
    }

    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

extension Color {
    /// A fixed (non-adaptive) color from a hex literal, used by sprite palettes.
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }
}
