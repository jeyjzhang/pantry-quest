import SwiftUI

private struct StoreModeKey: EnvironmentKey {
    static let defaultValue: StoreMode = .user
}

extension EnvironmentValues {
    /// Which store is open, so the UI can label the DEBUG sample kitchen.
    var storeMode: StoreMode {
        get { self[StoreModeKey.self] }
        set { self[StoreModeKey.self] = newValue }
    }
}
