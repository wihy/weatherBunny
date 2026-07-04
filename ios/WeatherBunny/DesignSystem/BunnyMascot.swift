import SwiftUI
import WeatherBunnyCore

/// WeatherBunny mascot slice.
/// Art source: design/assets/bunny-*.svg → Assets.xcassets (Bunny{Sunny,Cloudy,Rainy,Snowy}).
struct BunnyMascot: View {
    let variant: BunnyVariant
    var size: CGFloat = 120

    var body: some View {
        Image(WBTheme.bunnyImageName(for: variant))
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityLabel("WeatherBunny \(variant.rawValue)")
    }
}
