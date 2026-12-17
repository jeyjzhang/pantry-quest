import Foundation

/// Which on-disk store the app opens. Real user data and development sample
/// data never share a file.
enum StoreMode: Equatable {
    /// The person's real cookbook.
    case user
    /// DEBUG only: a separate, pre-seeded "Sample Kitchen" store.
    case sample
    /// In-memory store for SwiftUI previews and tests.
    case preview

    /// Launch argument that switches DEBUG builds to the sample store.
    static let sampleStoreArgument = "-PQUseSampleStore"

    static func resolve(arguments: [String]) -> StoreMode {
        #if DEBUG
        if arguments.contains(sampleStoreArgument) { return .sample }
        #endif
        return .user
    }

    var storeFileName: String? {
        switch self {
        case .user: "PantryQuest.store"
        case .sample: "PantryQuest-Sample.store"
        case .preview: nil
        }
    }
}
