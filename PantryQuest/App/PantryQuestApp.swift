import SwiftData
import SwiftUI

@main
struct PantryQuestApp: App {
    @State private var launch: AppLaunch

    init() {
        PQAppearance.configure()
        _launch = State(initialValue: AppLaunch.make())
    }

    var body: some Scene {
        WindowGroup {
            switch launch.result {
            case .success(let container):
                RootView()
                    .environment(\.storeMode, launch.mode)
                    .environment(\.recipeDraftStore, launch.draftStore)
                    .modelContainer(container)
            case .failure(let error):
                StoreUnavailableView(error: error, retry: { launch = AppLaunch.make() })
            }
        }
    }
}

/// Opens the right store for this launch and seeds the sample store in DEBUG.
struct AppLaunch {
    let mode: StoreMode
    let result: Result<ModelContainer, Error>
    let draftStore: any RecipeDraftStoring

    @MainActor
    static func make(arguments: [String] = ProcessInfo.processInfo.arguments) -> AppLaunch {
        let mode = StoreMode.resolve(arguments: arguments)
        do {
            let container = try PersistenceController.makeContainer(for: mode)
            #if DEBUG
            if mode == .sample {
                try SampleData.seedIfNeeded(container.mainContext)
            }
            #endif
            return AppLaunch(mode: mode, result: .success(container), draftStore: PersistenceController.makeDraftStore(for: mode))
        } catch {
            return AppLaunch(mode: mode, result: .failure(error), draftStore: InMemoryRecipeDraftStore())
        }
    }
}
