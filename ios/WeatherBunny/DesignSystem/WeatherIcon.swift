import SwiftUI
import WeatherBunnyCore

extension WBTheme {
    /// Custom weather icon slice per condition — art in Assets.xcassets (from design/assets/icon-*.svg).
    static func iconImageName(for condition: Condition) -> String {
        switch condition {
        case .clear: return "IconClear"
        case .partlyCloudy: return "IconPartlyCloudy"
        case .cloudy: return "IconCloudy"
        case .rain: return "IconRain"
        case .storm: return "IconStorm"
        case .snow: return "IconSnow"
        case .fog: return "IconFog"
        }
    }
}

/// Unified custom weather icon (replaces SF Symbols across hourly / daily / detail).
struct WeatherIcon: View {
    let condition: Condition
    var size: CGFloat = 26

    var body: some View {
        Image(WBTheme.iconImageName(for: condition))
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityLabel(conditionLabel(condition))
    }
}
