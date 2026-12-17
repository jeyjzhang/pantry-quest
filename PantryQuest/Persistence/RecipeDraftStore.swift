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

    /// How many unreadable drafts are kept aside before the oldest is deleted.
    static let keptUnreadableLimit = 3

    func load(key: String) -> StoredDraft? {
        let url = fileURL(for: key)
        guard let data = try? Data(contentsOf: url) else { return nil }
        if let stored = try? decoder.decode(StoredDraft.self, from: data) { return stored }
        // A draft that no longer decodes (damaged file, or written by a newer version) is
        // moved aside rather than left to be overwritten by the next autosave.
        setAsideUnreadable(url, key: key)
        return nil
    }

    /// Drafts that couldn't be read, newest first. Kept so the text can still be recovered.
    func unreadableDrafts() -> [URL] {
        let files = (try? FileManager.default.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: nil
        )) ?? []
        return files
            .filter { $0.lastPathComponent.contains(".unreadable-") }
            .sorted { Self.stamp(of: $0) > Self.stamp(of: $1) }
    }

    private static func stamp(of url: URL) -> Int {
        let name = url.deletingPathExtension().lastPathComponent
        guard let range = name.range(of: ".unreadable-") else { return 0 }
        return Int(name[range.upperBound...]) ?? 0
    }

    private func setAsideUnreadable(_ url: URL, key: String) {
        let stamp = Int(Date.now.timeIntervalSince1970 * 1000)
        let safe = key.filter { $0.isLetter || $0.isNumber || $0 == "-" }
        let target = directory.appending(path: "\(safe).unreadable-\(stamp).json", directoryHint: .notDirectory)
        do {
            try FileManager.default.moveItem(at: url, to: target)
        } catch {
            return
        }
        for old in unreadableDrafts().dropFirst(Self.keptUnreadableLimit) {
            try? FileManager.default.removeItem(at: old)
        }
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
