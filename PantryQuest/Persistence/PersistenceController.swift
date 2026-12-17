import Foundation
import SwiftData

/// Builds the SwiftData container. CloudKit is explicitly off for the MVP;
/// enabling sync later means passing `.private("iCloud.<id>")` here once the
/// entitlement exists — the models are already CloudKit-compatible.
enum PersistenceController {
    static let schema = Schema(versionedSchema: PantryQuestSchemaV1.self)

    @MainActor
    static func makeContainer(for mode: StoreMode) throws -> ModelContainer {
        let configuration: ModelConfiguration
        if let fileName = mode.storeFileName {
            configuration = ModelConfiguration(
                schema: schema,
                url: try storeURL(fileName: fileName),
                cloudKitDatabase: .none
            )
        } else {
            configuration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
        }
        return try ModelContainer(
            for: schema,
            migrationPlan: PantryQuestMigrationPlan.self,
            configurations: [configuration]
        )
    }

    /// Drafts live beside their store, so sample-kitchen drafts never mix with real ones.
    static func makeDraftStore(for mode: StoreMode) -> any RecipeDraftStoring {
        guard let fileName = mode.storeFileName,
              let storeURL = try? storeURL(fileName: fileName) else {
            return InMemoryRecipeDraftStore()
        }
        let folder = "Drafts-" + storeURL.deletingPathExtension().lastPathComponent
        return FileRecipeDraftStore(directory: storeURL.deletingLastPathComponent().appending(path: folder, directoryHint: .isDirectory))
    }

    static func storeURL(fileName: String) throws -> URL {
        let fileManager = FileManager.default
        let directory = try fileManager
            .url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appending(path: "Cookbook", directoryHint: .isDirectory)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appending(path: fileName, directoryHint: .notDirectory)
    }
}
