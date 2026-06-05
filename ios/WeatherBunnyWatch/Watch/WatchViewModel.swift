import Foundation
import WeatherBunnyCore

@MainActor
final class WatchViewModel: ObservableObject {
    @Published var payload: WatchPayload?
    @Published var hourly: [HourlyPoint] = []

    private let provider: WatchWeatherProviding
    private let client = WeatherAPIClient()
    var city = "Beijing"

    init(provider: WatchWeatherProviding = WatchConnectivityProvider.shared) {
        self.provider = provider
    }

    func load() async {
        payload = await provider.fetch(city: city)
        if let forecast = try? await client.fetchForecast(city: city) {
            hourly = Array(forecast.hourly.prefix(12))
        }
    }
}
