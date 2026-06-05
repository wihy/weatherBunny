import SwiftUI

/// Design tokens — source of truth is the Figma file (see DESIGN_SYSTEM.md §5).
enum WBTheme {
    // MARK: Colors
    static let ink = Color(hex: 0x1A1633)
    static let slate = Color(hex: 0x6B6588)
    static let muted = Color(hex: 0x7C7596)
    static let lilac = Color(hex: 0xF1ECFF)
    static let lilacDeep = Color(hex: 0xE7E0FF)
    static let sun = Color(hex: 0xFFC93C)
    static let sunDeep = Color(hex: 0xFF9E2C)
    static let coral = Color(hex: 0xFF7E6B)
    static let mint = Color(hex: 0x36D6A0)
    static let sky = Color(hex: 0x36C5FF)
    static let skyDeep = Color(hex: 0x1FA9F6)
    static let violet = Color(hex: 0x8B6BFF)
    static let violetDeep = Color(hex: 0x6B4BE6)
    static let rain = Color(hex: 0x5566B5)
    static let snow = Color(hex: 0xBFE9FF)

    // MARK: Radii
    static let radiusS: CGFloat = 14
    static let radiusM: CGFloat = 22
    static let radiusL: CGFloat = 30
    static let radiusXL: CGFloat = 40
    static let radiusPill: CGFloat = 999

    /// Hero gradient for clear sky: sky → violet, vertical.
    static let heroClear = LinearGradient(
        colors: [sky, violet], startPoint: .top, endPoint: .bottom)
    static let heroRain = LinearGradient(
        colors: [rain, violetDeep], startPoint: .top, endPoint: .bottom)
    static let heroSnow = LinearGradient(
        colors: [snow, sky], startPoint: .top, endPoint: .bottom)
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}
