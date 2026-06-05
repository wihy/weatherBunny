import Foundation
import WeatherBunnyCore

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var snapshot: WeatherSnapshot?
    @Published var forecast: Forecast?
    @Published var errorMessage: String?
    @Published var isLoading = false

    private let client: WeatherAPIClient
    var city: String = "Beijing"

    init(client: WeatherAPIClient = WeatherAPIClient()) {
        self.client = client
    }

    /// Fetch current weather and forecast in parallel; forecast failures
    /// degrade gracefully (synthesized hourly fallback).
    func load() async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        async let weatherTask = client.fetchWeather(city: city)
        async let forecastTask: Forecast? = try? client.fetchForecast(city: city)
        do {
            let snapshot = try await weatherTask
            self.snapshot = snapshot
            self.forecast = await forecastTask ?? Self.fallbackForecast(from: snapshot)
            PhoneSessionManager.shared.push(snapshot: snapshot)
        } catch {
            errorMessage = "天气加载失败,请稍后再试"
        }
    }

    /// Synthesized hourly curve used when /v1/forecast is unavailable (fake provider → 501).
    static func fallbackForecast(from snapshot: WeatherSnapshot) -> Forecast {
        let hourly = (0..<24).map { hour in
            HourlyPoint(time: String(format: "T%02d:00", hour),
                        tempC: snapshot.temp + 3 * sin(Double(hour - 6) / 24 * 2 * .pi),
                        condition: snapshot.condition)
        }
        return Forecast(city: snapshot.city, hourly: hourly, daily: [])
    }
}
