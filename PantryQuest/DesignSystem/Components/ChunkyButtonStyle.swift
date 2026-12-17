import SwiftUI

/// A tactile pixel button with a crisp outline and small pressed-state shift.
struct ChunkyButtonStyle: ButtonStyle {
    enum Variant {
        case primary, secondary, positive, danger

        var fill: Color {
            switch self {
            case .primary: PQColor.pumpkin
            case .secondary: PQColor.surface
            case .positive: PQColor.moss
            case .danger: PQColor.berry
            }
        }

        var foreground: Color {
            switch self {
            case .primary, .positive: PQColor.onAccent
            case .secondary: PQColor.ink
            case .danger: PQColor.onBerry
            }
        }
    }

    var variant: Variant = .primary
    var fullWidth = true

    func makeBody(configuration: Configuration) -> some View {
        ChunkyButtonBody(configuration: configuration, variant: variant, fullWidth: fullWidth)
    }
}

private struct ChunkyButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let variant: ChunkyButtonStyle.Variant
    let fullWidth: Bool

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let pressed = configuration.isPressed && isEnabled
        let depth: CGFloat = 2

        configuration.label
            .pqLabelStyle(PQFont.button)
            .foregroundStyle(isEnabled ? variant.foreground : PQColor.inkMuted)
            .multilineTextAlignment(.center)
            .padding(.horizontal, PQSpace.l)
            .padding(.vertical, PQSpace.m)
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: PQMetrics.buttonMinHeight)
            .background(
                PixelPanelBackground(
                    fill: isEnabled ? variant.fill : PQColor.surfaceSunken,
                    border: isEnabled ? PQColor.outline : PQColor.inkMuted,
                    showsShadow: false,
                    showsHighlight: isEnabled && !pressed
                )
            )
            .offset(y: pressed ? depth : 0)
            .padding(.bottom, depth)
            .contentShape(Rectangle())
            .animation(reduceMotion ? nil : .easeOut(duration: PQMotion.press), value: pressed)
    }
}

#Preview("Buttons") {
    VStack(spacing: PQSpace.l) {
        Button("Add Recipe") {}.buttonStyle(ChunkyButtonStyle(variant: .primary))
        Button("Open Original") {}.buttonStyle(ChunkyButtonStyle(variant: .secondary))
        Button("Mark Cooked") {}.buttonStyle(ChunkyButtonStyle(variant: .positive))
        Button("Delete") {}.buttonStyle(ChunkyButtonStyle(variant: .danger))
        Button("Disabled") {}.buttonStyle(ChunkyButtonStyle()).disabled(true)
    }
    .padding()
    .background(PaperBackground())
}
