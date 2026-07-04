import Foundation
import WeatherBunnyCore

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var snapshot: WeatherSnapshot?
    @Published var forecast: Forecast?
    @Published var errorMessage: String?
    @Published var isLoading = false
    /// True when hourly points came from a real /v1/forecast response
    /// (the synthesized fallback should not show a "now" highlight).
    @Published var hourlyIsReal = false

    private let client: WeatherAPIClient
    var city: String

    init(client: WeatherAPIClient = WeatherAPIClient(), city: String? = nil) {
        self.client = client
        self.city = city
            ?? UserDefaults.standard.string(forKey: "defaultCity")
            ?? "Beijing"
    }

    private var preferredUnit: String {
        UserDefaults.standard.string(forKey: "unit") ?? "c"
    }

    /// Fetch current weather and forecast in parallel; forecast failures
    /// degrade gracefully (synthesized hourly fallback).
    func load() async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        let unit = preferredUnit
        async let weatherTask = client.fetchWeather(city: city, unit: unit)
        async let forecastTask: Forecast? = try? client.fetchForecast(city: city)
        do {
            let snapshot = try await weatherTask
            self.snapshot = snapshot
            if let real = await forecastTask {
                self.forecast = real
                self.hourlyIsReal = true
            } else {
                self.forecast = Self.fallbackForecast(from: snapshot)
                self.hourlyIsReal = false
            }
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
