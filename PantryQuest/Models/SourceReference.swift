import Foundation
import SwiftData

/// Where a recipe came from, plus the outcome of any import attempt.
@Model
final class SourceReference {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var urlString: String?
    /// Canonical key from `URLNormalizer`, used for duplicate detection.
    var normalizedURL: String?
    var sourceName: String?
    var creatorName: String?
    var platformRaw: String = "manual"
    var importStatusRaw: String = "notAttempted"
    var lastCheckedAt: Date?

    var recipe: Recipe?

    init(
        id: UUID = UUID(),
        url: URL? = nil,
        sourceName: String? = nil,
        creatorName: String? = nil,
        platform: SourcePlatform,
        importStatus: ImportStatus = .notAttempted,
        createdAt: Date = .now
    ) {
        self.id = id
        self.urlString = url?.absoluteString
        self.normalizedURL = url.flatMap(URLNormalizer.normalizedKey(for:))
        self.sourceName = sourceName
        self.creatorName = creatorName
        self.platformRaw = platform.rawValue
        self.importStatusRaw = importStatus.rawValue
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}

extension SourceReference {
    var url: URL? {
        guard let urlString else { return nil }
        return URL(string: urlString)
    }

    var platform: SourcePlatform {
        get { SourcePlatform(rawValue: platformRaw) ?? .manual }
        set { platformRaw = newValue.rawValue }
    }

    var importStatus: ImportStatus {
        get { ImportStatus(rawValue: importStatusRaw) ?? .notAttempted }
        set { importStatusRaw = newValue.rawValue }
    }
}
