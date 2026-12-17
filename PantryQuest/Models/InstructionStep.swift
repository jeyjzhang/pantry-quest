import Foundation
import SwiftData

/// One ordered instruction step.
@Model
final class InstructionStep {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var sortIndex: Int = 0
    var text: String = ""
    var isUncertain: Bool = false

    var recipe: Recipe?

    init(id: UUID = UUID(), text: String, isUncertain: Bool = false, sortIndex: Int, createdAt: Date = .now) {
        self.id = id
        self.text = text
        self.isUncertain = isUncertain
        self.sortIndex = sortIndex
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}
