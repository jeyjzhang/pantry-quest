import SwiftUI

/// Numbered steps, each with its number in a small inventory slot.
struct InstructionListView: View {
    let steps: [InstructionStep]

    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = 32

    var body: some View {
        if steps.isEmpty {
            Text("No steps written yet.")
                .font(PQFont.callout)
                .foregroundStyle(PQColor.inkMuted)
        } else {
            VStack(alignment: .leading, spacing: PQSpace.l) {
                ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                    HStack(alignment: .top, spacing: PQSpace.m) {
                        Text("\(index + 1)")
                            .font(PQFont.heading)
                            .monospacedDigit()
                            .foregroundStyle(PQColor.onAccent)
                            .minimumScaleFactor(0.6)
                            .frame(width: badgeSize, height: badgeSize)
                            .background(PixelPanelBackground(fill: PQColor.moss, showsShadow: false, showsHighlight: true))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: PQSpace.xs) {
                            Text(step.text)
                                .font(PQFont.body)
                                .foregroundStyle(PQColor.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            if step.isUncertain {
                                UncertainBadge()
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Step \(index + 1) of \(steps.count). \(step.text)" + (step.isUncertain ? ". Imported automatically, please double-check" : ""))
                }
            }
        }
    }
}
