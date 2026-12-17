import SwiftUI

/// A square, bevelled slot like a game inventory cell, with an optional
/// stack counter in the corner and a gold ring when selected.
struct InventorySlot<Content: View>: View {
    var accent: PQAccent = .moss
    var count: Int?
    var isSelected = false
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            PixelCornerShape().fill(isSelected ? PQColor.gold : PQColor.outline)
            ZStack {
                PixelCornerShape().fill(PQColor.slotFill)
                PixelCornerShape().fill(accent.wash)
            }
            .padding(PQMetrics.borderWidth)
            bevel.padding(PQMetrics.borderWidth)
            content()
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay(alignment: .bottomTrailing) {
            if let count {
                Text("×\(count)")
                    .font(PQFont.counter)
                    .monospacedDigit()
                    .foregroundStyle(PQColor.onCocoa)
                    .padding(.horizontal, PQSpace.xs + 1)
                    .padding(.vertical, PQSpace.xxs)
                    .background(Rectangle().fill(PQColor.outline))
                    .padding(PQSpace.xs)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .accessibilityHidden(true)
            }
        }
    }

    /// Dark inner edge top/left, light inner edge bottom/right.
    private var bevel: some View {
        let px = PQMetrics.pixel
        return ZStack {
            VStack(spacing: 0) {
                Rectangle().fill(PQColor.slotShade).frame(height: px)
                Spacer(minLength: 0)
                Rectangle().fill(PQColor.highlight).frame(height: px)
            }
            .padding(.horizontal, 2 * PQMetrics.cornerStep)
            HStack(spacing: 0) {
                Rectangle().fill(PQColor.slotShade).frame(width: px)
                Spacer(minLength: 0)
                Rectangle().fill(PQColor.highlight).frame(width: px)
            }
            .padding(.vertical, 2 * PQMetrics.cornerStep)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: PQSpace.m) {
        InventorySlot(accent: .moss, count: 3) { PixelSprite(SpriteLibrary.potSteamA) }
        InventorySlot(accent: .berry, count: 12, isSelected: true) { PixelSprite(SpriteLibrary.mushroom, pixelSize: 4) }
        InventorySlot(accent: .gold) { PixelSprite(SpriteLibrary.jar, pixelSize: 4) }
    }
    .frame(height: 96)
    .padding()
    .background(PaperBackground())
}
