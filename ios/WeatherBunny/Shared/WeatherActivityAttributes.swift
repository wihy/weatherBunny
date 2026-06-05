import ActivityKit
import Foundation

/// Live Activity contract — shared between the app and the widget extension.
/// APNs updates push `aps.content-state` matching ContentState (event=update).
struct WeatherActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var temp: Int
        var condition: String
        var outfitTitle: String
        var rainAlert: String?
    }

    var city: String
}
