import SwiftUI

extension RecipeStatus {
    var sprite: SpriteArt {
        switch self {
        case .wantToTry: SpriteLibrary.bookmark
        case .cooked: SpriteLibrary.check
        case .regularRotation: SpriteLibrary.medal
        }
    }

    var accent: PQAccent {
        switch self {
        case .wantToTry: .pumpkin
        case .cooked: .moss
        case .regularRotation: .gold
        }
    }
}

/// Status pill: icon + text + color, so status never relies on color alone.
struct StatusBadge: View {
    let status: RecipeStatus
    var compact = false

    var body: some View {
        HStack(spacing: PQSpace.xs) {
            PixelSprite(status.sprite, pixelSize: 2)
            if !compact {
                Text(status.displayName)
                    .pqLabelStyle()
                    .foregroundStyle(PQColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, PQSpace.s)
        .padding(.vertical, PQSpace.xs + 1)
        .background(
            ZStack {
                PixelPanelBackground(fill: PQColor.surface, showsShadow: false, showsHighlight: false)
                PixelCornerShape().fill(status.accent.wash).padding(PQMetrics.borderWidth)
            }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Status: \(status.displayName)")
    }
}

/// A user tag chip. Uses the reading font because tags are user content.
struct TagChip: View {
    let name: String

    var body: some View {
        Text("#\(name)")
            .font(PQFont.caption)
            .foregroundStyle(PQColor.ink)
            .padding(.horizontal, PQSpace.s)
            .padding(.vertical, PQSpace.xs + 1)
            .background(PixelPanelBackground(fill: PQColor.surfaceSunken, showsShadow: false, showsHighlight: false))
            .accessibilityLabel("Tag: \(name)")
    }
}

/// Marks data an importer guessed at, so the user knows to check it.
struct UncertainBadge: View {
    @ScaledMetric(relativeTo: .caption2) private var markSize: CGFloat = 14

    var body: some View {
        HStack(spacing: PQSpace.xs) {
            Text("?")
                .font(PQFont.counter)
                .foregroundStyle(PQColor.onAccent)
                .frame(minWidth: markSize, minHeight: markSize)
                .background(PixelCornerShape(step: 1.5).fill(PQColor.gold))
            Text("Double-check")
                .pqLabelStyle(PQFont.counter)
                .foregroundStyle(PQColor.inkMuted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Imported automatically. Please double-check.")
    }
}

#Preview {
    VStack(alignment: .leading, spacing: PQSpace.m) {
        ForEach(RecipeStatus.allCases) { StatusBadge(status: $0) }
        HStack { TagChip(name: "weeknight"); TagChip(name: "cozy") }
        UncertainBadge()
    }
    .padding()
    .background(PaperBackground())
}
