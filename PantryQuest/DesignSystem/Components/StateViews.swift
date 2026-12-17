import SwiftUI

/// A pot whose steam drifts between two frames. Static under Reduce Motion.
struct SimmeringPot: View {
    var pixelSize: CGFloat = 5
    var label: String? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            PixelSprite(SpriteLibrary.potSteamA, pixelSize: pixelSize, label: label)
        } else {
            TimelineView(.periodic(from: .now, by: 0.6)) { timeline in
                let tick = Int(timeline.date.timeIntervalSinceReferenceDate / 0.6)
                PixelSprite(tick.isMultiple(of: 2) ? SpriteLibrary.potSteamA : SpriteLibrary.potSteamB, pixelSize: pixelSize, label: label)
            }
        }
    }
}

/// Friendly empty state: sprite, pixel heading, readable message, optional action.
struct EmptyStateView<Art: View>: View {
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?
    @ViewBuilder var art: () -> Art

    var body: some View {
        VStack(spacing: PQSpace.m) {
            art()
                .padding(.bottom, PQSpace.xs)
            Text(title)
                .pqHeadingStyle()
                .foregroundStyle(PQColor.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .font(PQFont.callout)
                .foregroundStyle(PQColor.inkMuted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(ChunkyButtonStyle(variant: .primary, fullWidth: false))
                    .padding(.top, PQSpace.s)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PQSpace.m)
    }
}

/// Three hopping squares. Shows a static label under Reduce Motion.
struct PixelLoadingIndicator: View {
    var label = "Loading"

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: PQSpace.m) {
            if !reduceMotion {
                TimelineView(.periodic(from: .now, by: 0.2)) { timeline in
                    let tick = Int(timeline.date.timeIntervalSinceReferenceDate / 0.2) % 3
                    HStack(spacing: PQSpace.xs) {
                        ForEach(0..<3, id: \.self) { index in
                            Rectangle()
                                .fill(index == tick ? PQColor.pumpkin : PQColor.inkMuted.opacity(0.5))
                                .frame(width: 8, height: 8)
                                .offset(y: index == tick ? -4 : 0)
                        }
                    }
                }
            }
            Text(label)
                .pqLabelStyle()
                .foregroundStyle(PQColor.inkMuted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }
}

/// Inline error message on a berry-edged panel with a text icon (not color alone).
struct ErrorBanner: View {
    let title: String
    let message: String

    @ScaledMetric(relativeTo: .headline) private var markSize: CGFloat = 28

    var body: some View {
        HStack(alignment: .top, spacing: PQSpace.m) {
            Text("!")
                .font(PQFont.heading)
                .foregroundStyle(PQColor.onBerry)
                .frame(minWidth: markSize, minHeight: markSize)
                .background(PixelCornerShape(step: 2).fill(PQColor.berry))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: PQSpace.xs) {
                Text(title)
                    .pqHeadingStyle()
                    .foregroundStyle(PQColor.ink)
                Text(message)
                    .font(PQFont.callout)
                    .foregroundStyle(PQColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(PQSpace.l)
        .pixelPanel(fill: PQColor.surface, border: PQColor.berry)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Error. \(title). \(message)")
    }
}

#Preview("States") {
    ScrollView {
        VStack(spacing: PQSpace.xl) {
            EmptyStateView(title: "Nothing simmering yet", message: "Add your first recipe to start your cookbook.", actionTitle: "Add Recipe", action: {}) {
                SimmeringPot()
            }
            PixelLoadingIndicator(label: "Reading recipe")
            ErrorBanner(title: "Couldn't open link", message: "This post may be private or deleted. Paste the caption instead.")
        }
        .padding()
    }
    .background(PaperBackground())
}
