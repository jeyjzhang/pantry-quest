import Foundation
import SwiftData

/// Progress through cooking mode, so an interrupted session can resume.
@Model
final class CookingSession {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var currentStepIndex: Int = 0
    /// Comma-separated ingredient UUIDs; a plain string keeps the model CloudKit-friendly.
    var checkedIngredientIDsRaw: String = ""
    var completedAt: Date?

    var recipe: Recipe?

    init(id: UUID = UUID(), currentStepIndex: Int = 0, createdAt: Date = .now) {
        self.id = id
        self.currentStepIndex = currentStepIndex
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}

extension CookingSession {
    var checkedIngredientIDs: Set<UUID> {
        get {
            Set(checkedIngredientIDsRaw.split(separator: ",").compactMap { UUID(uuidString: String($0)) })
        }
        set {
            checkedIngredientIDsRaw = newValue.map(\.uuidString).sorted().joined(separator: ",")
        }
    }
}
