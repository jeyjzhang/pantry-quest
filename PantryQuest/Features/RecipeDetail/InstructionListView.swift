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
            // Step numbers looked up once per render instead of re-enumerating rows.
            let numbers = Dictionary(steps.enumerated().map { ($1.id, $0 + 1) }, uniquingKeysWith: { first, _ in first })
            let total = steps.count
            VStack(alignment: .leading, spacing: PQSpace.l) {
                ForEach(steps) { step in
                    let number = numbers[step.id] ?? 0
                    HStack(alignment: .top, spacing: PQSpace.m) {
                        Text("\(number)")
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
                    .accessibilityLabel("Step \(number) of \(total). \(step.text)" + (step.isUncertain ? ". Imported automatically, please double-check" : ""))
                }
            }
        }
    }
}
