import SwiftUI

/// Parchment background with deterministic pixel flecks for a paper feel.
struct PaperBackground: View {
    var body: some View {
        PQColor.background
            .overlay {
                Canvas { context, size in
                    var generator = SeededGenerator(seed: 0x5EED_CAFE)
                    let cell = PQMetrics.pixel
                    let count = Int(size.width * size.height / 700)
                    var flecks = Path()
                    for _ in 0..<count {
                        let x = (CGFloat.random(in: 0..<max(size.width, 1), using: &generator) / cell).rounded(.down) * cell
                        let y = (CGFloat.random(in: 0..<max(size.height, 1), using: &generator) / cell).rounded(.down) * cell
                        flecks.addRect(CGRect(x: x, y: y, width: cell, height: cell))
                    }
                    context.fill(flecks, with: .color(PQColor.paperFleck))
                }
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

/// SplitMix64 — a tiny deterministic generator so textures don't shimmer between renders.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
