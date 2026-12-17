import Foundation

/// Human-readable text for recipe values, shared by views and accessibility labels.
enum RecipeFormatting {
    private static let durationFormatter: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .short
        formatter.zeroFormattingBehavior = .dropAll
        return formatter
    }()

    private static let spokenDurationFormatter: DateComponentsFormatter = {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .full
        formatter.zeroFormattingBehavior = .dropAll
        return formatter
    }()

    /// "1 hr, 15 min". Returns nil for nil or non-positive values.
    static func duration(minutes: Int?) -> String? {
        guard let minutes, minutes > 0 else { return nil }
        return durationFormatter.string(from: TimeInterval(minutes * 60))
    }

    /// "1 hour, 15 minutes" for VoiceOver.
    static func spokenDuration(minutes: Int?) -> String? {
        guard let minutes, minutes > 0 else { return nil }
        return spokenDurationFormatter.string(from: TimeInterval(minutes * 60))
    }

    /// A single sentence describing a recipe for VoiceOver.
    static func accessibilitySummary(for recipe: Recipe) -> String {
        var parts = [recipe.title.isEmpty ? "Untitled recipe" : recipe.title]
        if recipe.isFavorite { parts.append("Favorite") }
        parts.append(recipe.status.displayName)
        if let total = spokenDuration(minutes: recipe.totalMinutes) {
            parts.append("Total time \(total)")
        }
        return parts.joined(separator: ", ")
    }

    /// A short, stable number derived from text, used to pick decorative art.
    /// (`String.hashValue` changes on every launch, so it can't be used.)
    static func stableIndex(for text: String, modulo count: Int) -> Int {
        guard count > 0 else { return 0 }
        let sum = text.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0x7FFF_FFFF }
        return sum % count
    }
}
