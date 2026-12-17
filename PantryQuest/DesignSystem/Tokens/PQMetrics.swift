import CoreGraphics

/// 4-pt spacing scale.
enum PQSpace {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

/// Pixel geometry shared by every component.
enum PQMetrics {
    /// One "art pixel" in points.
    static let pixel: CGFloat = 3
    static let borderWidth: CGFloat = 3
    /// Size of each step in a stepped pixel corner.
    static let cornerStep: CGFloat = 3
    /// How far a chunky button travels when pressed.
    static let buttonDepth: CGFloat = 4
    static let buttonMinHeight: CGFloat = 52
    static let minTouchTarget: CGFloat = 44
}

/// Restrained motion timings.
enum PQMotion {
    static let press: Double = 0.08
    static let quick: Double = 0.18
    static let gentle: Double = 0.35
}
