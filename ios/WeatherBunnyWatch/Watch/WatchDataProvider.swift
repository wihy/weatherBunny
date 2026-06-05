import Foundation
import WeatherBunnyCore

protocol WatchWeatherProviding {
    func fetch(city: String) async -> WatchPayload?
}

/// Direct network fetch — used when the phone is unreachable.
struct WatchDataProvider: WatchWeatherProviding {
    let client = WeatherAPIClient()

    func fetch(city: String) async -> WatchPayload? {
        guard let snapshot = try? await client.fetchWeather(city: city) else { return nil }
        return WatchPayload(snapshot: snapshot)
    }
}
