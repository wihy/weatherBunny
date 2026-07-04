import SwiftUI
import WeatherBunnyCore

/// Design tokens — source of truth is the Figma file (see DESIGN_SYSTEM.md §5)
/// and design/mockups/index.html (v0.7 "Bunny Lilac").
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
    static let coralSoft = Color(hex: 0xFFE9E4)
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

    // MARK: Hero gradients (see design/INTERACTION.md §1)
    static let heroClear = LinearGradient(
        colors: [sky, violet], startPoint: .top, endPoint: .bottom)
    static let heroPartly = LinearGradient(
        colors: [skyDeep, violet], startPoint: .top, endPoint: .bottom)
    static let heroCloudy = LinearGradient(
        colors: [slate, violetDeep], startPoint: .top, endPoint: .bottom)
    static let heroRain = LinearGradient(
        colors: [rain, violetDeep], startPoint: .top, endPoint: .bottom)
    static let heroSnow = LinearGradient(
        colors: [snow, sky], startPoint: .top, endPoint: .bottom)
    static let heroStorm = LinearGradient(
        colors: [Color(hex: 0x3E3A66), violetDeep], startPoint: .top, endPoint: .bottom)
    static let heroFog = LinearGradient(
        colors: [Color(hex: 0x9A98B4), Color(hex: 0x6E6A92)], startPoint: .top, endPoint: .bottom)
    static let heroNight = LinearGradient(
        colors: [ink, violetDeep], startPoint: .top, endPoint: .bottom)

    /// condition × is_day → hero gradient (all 7 conditions distinct; see design/INTERACTION.md §1).
    static func hero(for condition: Condition, isDay: Bool = true) -> LinearGradient {
        guard isDay else { return heroNight }
        switch condition {
        case .clear: return heroClear
        case .partlyCloudy: return heroPartly
        case .cloudy: return heroCloudy
        case .fog: return heroFog
        case .rain: return heroRain
        case .storm: return heroStorm
        case .snow: return heroSnow
        }
    }

    /// Text color on top of the hero gradient (snow is light → ink).
    static func heroForeground(for condition: Condition, isDay: Bool = true) -> Color {
        (isDay && condition == .snow) ? ink : .white
    }

    /// Bunny mascot slice per variant — art in Assets.xcassets (from design/assets/bunny-*.svg).
    static func bunnyImageName(for variant: BunnyVariant) -> String {
        switch variant {
        case .sunny: return "BunnySunny"
        case .cloudy: return "BunnyCloudy"
        case .rainy: return "BunnyRainy"
        case .snowy: return "BunnySnowy"
        }
    }

    /// Emoji fallback (kept for widgets / low-fi surfaces).
    static func bunnyEmoji(for variant: BunnyVariant) -> String {
        switch variant {
        case .sunny: return "☀️🐰"
        case .cloudy: return "☁️🐰"
        case .rainy: return "🌧️🐰"
        case .snowy: return "⛄️🐰"
        }
    }

    /// Outfit items that are weather-driven add-ons → coral warn chips.
    static let warnItems: Set<String> = ["雨伞", "保暖靴", "防风外套", "夜间反光挂饰"]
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
