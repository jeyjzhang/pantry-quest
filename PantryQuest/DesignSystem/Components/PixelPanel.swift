import SwiftUI

/// A rectangle whose corners are cut in two pixel steps, like a hand-drawn
/// game window.
struct PixelCornerShape: Shape {
    var step: CGFloat = PQMetrics.cornerStep

    func path(in rect: CGRect) -> Path {
        let s = min(step, min(rect.width, rect.height) / 4)
        let (minX, minY, maxX, maxY) = (rect.minX, rect.minY, rect.maxX, rect.maxY)
        let points: [CGPoint] = [
            CGPoint(x: minX + 2 * s, y: minY),
            CGPoint(x: maxX - 2 * s, y: minY),
            CGPoint(x: maxX - 2 * s, y: minY + s),
            CGPoint(x: maxX - s, y: minY + s),
            CGPoint(x: maxX - s, y: minY + 2 * s),
            CGPoint(x: maxX, y: minY + 2 * s),
            CGPoint(x: maxX, y: maxY - 2 * s),
            CGPoint(x: maxX - s, y: maxY - 2 * s),
            CGPoint(x: maxX - s, y: maxY - s),
            CGPoint(x: maxX - 2 * s, y: maxY - s),
            CGPoint(x: maxX - 2 * s, y: maxY),
            CGPoint(x: minX + 2 * s, y: maxY),
            CGPoint(x: minX + 2 * s, y: maxY - s),
            CGPoint(x: minX + s, y: maxY - s),
            CGPoint(x: minX + s, y: maxY - 2 * s),
            CGPoint(x: minX, y: maxY - 2 * s),
            CGPoint(x: minX, y: minY + 2 * s),
            CGPoint(x: minX + s, y: minY + 2 * s),
            CGPoint(x: minX + s, y: minY + s),
            CGPoint(x: minX + 2 * s, y: minY + s),
        ]
        var path = Path()
        path.addLines(points)
        path.closeSubpath()
        return path
    }
}

/// A high-contrast pixel-cornered panel.
///
/// Panels deliberately avoid drop shadows. The outline and subtle inner
/// highlight keep the game-menu character without muddying nearby text.
struct PixelPanelBackground: View {
    var fill: Color = PQColor.surface
    var border: Color = PQColor.outline
    var showsShadow = false
    var showsHighlight = true

    var body: some View {
        ZStack {
            // Kept as an input for source compatibility; shadows are suppressed.
            PixelCornerShape().fill(border)
            ZStack {
                // Opaque base so translucent fills never reveal the border beneath.
                PixelCornerShape().fill(PQColor.surface)
                PixelCornerShape().fill(fill)
            }
            .padding(PQMetrics.borderWidth)
        }
        .overlay(alignment: .top) {
            if showsHighlight {
                Rectangle()
                    .fill(PQColor.highlight)
                    .frame(height: PQMetrics.pixel)
                    .padding(.horizontal, PQMetrics.borderWidth + 2 * PQMetrics.cornerStep)
                    .padding(.top, PQMetrics.borderWidth)
            }
        }
        .accessibilityHidden(true)
    }
}

extension View {
    /// Places the view on a crisp, shadow-free pixel panel.
    func pixelPanel(
        fill: Color = PQColor.surface,
        border: Color = PQColor.outline,
        shadow: Bool = false,
        highlight: Bool = true
    ) -> some View {
        background(PixelPanelBackground(fill: fill, border: border, showsShadow: shadow, showsHighlight: highlight))
    }
}

#Preview("Panels") {
    VStack(spacing: PQSpace.l) {
        Text("A cozy panel")
            .font(PQFont.body)
            .foregroundStyle(PQColor.ink)
            .padding(PQSpace.l)
            .pixelPanel()
        Text("Sunken, no shadow")
            .font(PQFont.body)
            .foregroundStyle(PQColor.ink)
            .padding(PQSpace.l)
            .pixelPanel(fill: PQColor.surfaceSunken, shadow: false)
    }
    .padding()
    .background(PaperBackground())
}
