import UIKit

/// UIKit appearance for the pieces SwiftUI still draws with UIKit (navigation and tab bars).
enum PQAppearance {
    @MainActor
    static func configure() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = PQUIColor.background
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [
            .foregroundColor: PQUIColor.ink,
            .font: PQFont.uiRounded(.headline, size: 17, weight: .semibold),
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: PQUIColor.ink,
            .font: PQFont.uiRounded(.largeTitle, size: 32, weight: .bold),
        ]
        let buttonAppearance = UIBarButtonItemAppearance()
        buttonAppearance.normal.titleTextAttributes = [
            .foregroundColor: PQUIColor.ink,
            .font: PQFont.uiRounded(.body, size: 17, weight: .regular),
        ]
        appearance.buttonAppearance = buttonAppearance
        appearance.backButtonAppearance = buttonAppearance

        let navigationBar = UINavigationBar.appearance()
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.tintColor = PQUIColor.ink

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = PQUIColor.surface
        tabAppearance.shadowColor = PQUIColor.outline
        let itemFont = PQFont.uiRounded(.caption2, size: 11, weight: .semibold)
        for layout in [tabAppearance.stackedLayoutAppearance, tabAppearance.inlineLayoutAppearance, tabAppearance.compactInlineLayoutAppearance] {
            layout.normal.iconColor = PQUIColor.inkMuted
            layout.normal.titleTextAttributes = [.foregroundColor: PQUIColor.inkMuted, .font: itemFont]
            layout.selected.iconColor = PQUIColor.selectedTab
            layout.selected.titleTextAttributes = [.foregroundColor: PQUIColor.ink, .font: itemFont]
        }
        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = tabAppearance
        tabBar.scrollEdgeAppearance = tabAppearance
    }
}
