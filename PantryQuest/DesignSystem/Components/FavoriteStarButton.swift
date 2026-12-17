import SwiftUI

/// Star toggle with a short sparkle burst when turned on.
struct FavoriteStarButton: View {
    let isFavorite: Bool
    let action: @MainActor () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var burst = false

    var body: some View {
        Button {
            let turningOn = !isFavorite
            action()
            guard turningOn, !reduceMotion else { return }
            burst = false
            withAnimation(.easeOut(duration: PQMotion.gentle)) { burst = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + PQMotion.gentle) { burst = false }
        } label: {
            ZStack {
                ForEach(0..<4, id: \.self) { index in
                    PixelSprite(SpriteLibrary.sparkle, pixelSize: 1.5)
                        .offset(sparkleOffset(index: index, expanded: burst))
                        .opacity(burst ? 1 : 0)
                }
                PixelSprite(isFavorite ? SpriteLibrary.star : SpriteLibrary.starEmpty, pixelSize: 3)
                    .scaleEffect(burst ? 1.15 : 1)
            }
            .frame(minWidth: PQMetrics.minTouchTarget, minHeight: PQMetrics.minTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Favorite")
        .accessibilityValue(isFavorite ? "On" : "Off")
        .accessibilityAddTraits(.isToggle)
        .accessibilityHint(isFavorite ? "Removes this recipe from favorites" : "Adds this recipe to favorites")
    }

    private func sparkleOffset(index: Int, expanded: Bool) -> CGSize {
        let distance: CGFloat = expanded ? 22 : 6
        let directions: [(CGFloat, CGFloat)] = [(-1, -1), (1, -1), (-1, 1), (1, 1)]
        let (dx, dy) = directions[index]
        return CGSize(width: dx * distance, height: dy * distance)
    }
}

/// A pixel checkbox whose check bounces in (fades under Reduce Motion).
struct PixelCheckbox: View {
    let isChecked: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 26

    var body: some View {
        ZStack {
            PixelPanelBackground(fill: isChecked ? PQColor.moss.opacity(0.35) : PQColor.surface, showsShadow: false, showsHighlight: false)
            if isChecked {
                PixelSprite(SpriteLibrary.check, pixelSize: max(2, size / 13))
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.3).combined(with: .opacity))
            }
        }
        .frame(width: size, height: size)
        .animation(reduceMotion ? .easeOut(duration: PQMotion.quick) : .spring(response: 0.28, dampingFraction: 0.5), value: isChecked)
        .accessibilityHidden(true)
    }
}
