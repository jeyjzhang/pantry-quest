import Foundation
import SwiftData

/// A free-form label such as "weeknight" or "spicy".
@Model
final class Tag {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var name: String = ""
    /// Lower-cased, trimmed form used to prevent near-duplicate tags.
    var normalizedName: String = ""

    @Relationship(deleteRule: .nullify)
    var recipes: [Recipe]? = []

    init(id: UUID = UUID(), name: String, createdAt: Date = .now) {
        self.id = id
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.name = trimmed
        self.normalizedName = Tag.normalize(trimmed)
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }

    static func normalize(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "#"))
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .lowercased()
    }
}
