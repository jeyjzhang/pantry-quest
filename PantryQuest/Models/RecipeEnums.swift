import Foundation

/// Where a recipe is in the cook's life. Stored as a raw string on `Recipe`.
enum RecipeStatus: String, CaseIterable, Identifiable, Codable {
    case wantToTry
    case cooked
    case regularRotation

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .wantToTry: "Want to Try"
        case .cooked: "Cooked"
        case .regularRotation: "Regular Rotation"
        }
    }
}

/// The kind of place a recipe came from.
enum SourcePlatform: String, CaseIterable, Codable {
    case instagram
    case website
    case pastedText
    case manual

    var displayName: String {
        switch self {
        case .instagram: "Instagram"
        case .website: "Website"
        case .pastedText: "Pasted text"
        case .manual: "Written by hand"
        }
    }
}

/// Outcome of the most recent attempt to read details from a source link.
enum ImportStatus: String, CaseIterable, Codable {
    case notAttempted
    case succeeded
    case partial
    case failed
}
