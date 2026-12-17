import Foundation
import SwiftUI

/// A draft plus when it was last autosaved.
struct StoredDraft: Codable, Equatable {
    var draft: RecipeDraft
    var savedAt: Date
}

/// Keeps unsaved editor drafts so editing survives interruptions and app termination.
protocol RecipeDraftStoring: AnyObject {
    func load(key: String) -> StoredDraft?
    func save(_ draft: StoredDraft, key: String) throws
    func remove(key: String)
}

enum RecipeDraftKeys {
    static let newRecipe = "new-recipe"

    static func key(for recipeID: UUID?) -> String {
        recipeID?.uuidString ?? newRecipe
    }
}

/// One JSON file per draft in Application Support. Kept out of the SwiftData
/// store so a half-written recipe never appears in the cookbook or syncs.
final class FileRecipeDraftStore: RecipeDraftStoring {
    let directory: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(directory: URL) {
        self.directory = directory
    }

    func load(key: String) -> StoredDraft? {
        guard let data = try? Data(contentsOf: fileURL(for: key)) else { return nil }
        return try? decoder.decode(StoredDraft.self, from: data)
    }

    func save(_ draft: StoredDraft, key: String) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try encoder.encode(draft)
        try data.write(to: fileURL(for: key), options: [.atomic, .completeFileProtection])
    }

    func remove(key: String) {
        try? FileManager.default.removeItem(at: fileURL(for: key))
    }

    private func fileURL(for key: String) -> URL {
        let safe = key.filter { $0.isLetter || $0.isNumber || $0 == "-" }
        return directory.appending(path: "\(safe).json", directoryHint: .notDirectory)
    }
}

/// For previews and tests.
final class InMemoryRecipeDraftStore: RecipeDraftStoring {
    private var drafts: [String: StoredDraft] = [:]

    func load(key: String) -> StoredDraft? { drafts[key] }
    func save(_ draft: StoredDraft, key: String) throws { drafts[key] = draft }
    func remove(key: String) { drafts[key] = nil }
}

private struct RecipeDraftStoreKey: EnvironmentKey {
    static let defaultValue: any RecipeDraftStoring = InMemoryRecipeDraftStore()
}

extension EnvironmentValues {
    var recipeDraftStore: any RecipeDraftStoring {
        get { self[RecipeDraftStoreKey.self] }
        set { self[RecipeDraftStoreKey.self] = newValue }
    }
}
