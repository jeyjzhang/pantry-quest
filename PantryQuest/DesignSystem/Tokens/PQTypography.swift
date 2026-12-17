import SwiftUI
import UIKit

/// One type family everywhere: SF Rounded. Hierarchy comes from size and
/// weight, not from switching faces, so every screen reads calmly. The cozy
/// game feel lives in the pixel panels, sprites and colors instead.
enum PQFont {
    static let display = Font.system(.title, design: .rounded, weight: .bold)
    static let title = Font.system(.title2, design: .rounded, weight: .bold)
    static let heading = Font.system(.headline, design: .rounded, weight: .semibold)
    static let button = Font.system(.headline, design: .rounded, weight: .semibold)
    static let label = Font.system(.footnote, design: .rounded, weight: .semibold)
    static let counter = Font.system(.caption2, design: .rounded, weight: .bold)

    static let body = Font.system(.body, design: .rounded)
    static let bodyEmphasis = Font.system(.body, design: .rounded, weight: .semibold)
    static let callout = Font.system(.callout, design: .rounded)
    static let subheadline = Font.system(.subheadline, design: .rounded)
    static let footnote = Font.system(.footnote, design: .rounded)
    static let caption = Font.system(.caption, design: .rounded, weight: .medium)

    /// UIKit equivalent, for navigation bar appearance. Scales with Dynamic Type.
    static func uiRounded(_ style: UIFont.TextStyle, size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        let rounded = base.fontDescriptor.withDesign(.rounded).map { UIFont(descriptor: $0, size: size) } ?? base
        return UIFontMetrics(forTextStyle: style).scaledFont(for: rounded)
    }
}

extension View {
    /// Small label treatment (section labels, badges, buttons). Capped at a
    /// size where fixed-height chrome still fits; body text is never capped.
    func pqLabelStyle(_ font: Font = PQFont.label) -> some View {
        self.font(font)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    /// Heading treatment.
    func pqHeadingStyle(_ font: Font = PQFont.heading) -> some View {
        self.font(font)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}
