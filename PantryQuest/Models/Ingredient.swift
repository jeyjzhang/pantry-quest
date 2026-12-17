import Foundation
import SwiftData

/// One ingredient line. Quantity and unit are text so nothing is rounded or invented.
@Model
final class Ingredient {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var sortIndex: Int = 0
    var quantity: String?
    var unit: String?
    var name: String = ""
    var note: String?
    /// Set by importers when a value was guessed; cleared once the user confirms it.
    var isUncertain: Bool = false

    var section: IngredientSection?

    init(
        id: UUID = UUID(),
        quantity: String? = nil,
        unit: String? = nil,
        name: String,
        note: String? = nil,
        isUncertain: Bool = false,
        sortIndex: Int,
        createdAt: Date = .now
    ) {
        self.id = id
        self.quantity = quantity
        self.unit = unit
        self.name = name
        self.note = note
        self.isUncertain = isUncertain
        self.sortIndex = sortIndex
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}

extension Ingredient {
    /// "2 cups", "3", "pinch" — or nil when neither a quantity nor a unit is known.
    var measureText: String? {
        let parts = [quantity, unit]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    /// The full line as it would be read aloud, e.g. "2 cups flour, sifted".
    var spokenText: String {
        var text = [measureText, name].compactMap { $0 }.joined(separator: " ")
        if let note, !note.isEmpty { text += ", \(note)" }
        return text
    }
}
