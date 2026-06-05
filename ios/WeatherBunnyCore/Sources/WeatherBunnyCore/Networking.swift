import Foundation

public struct APIConfig: Sendable {
    public var baseURL: URL

    public init(baseURL: URL = URL(string: "http://localhost:8000")!) {
        self.baseURL = baseURL
    }
}

public enum APIError: Error, Equatable {
    case badURL
    case http(Int)
    case decoding
}

public final class WeatherAPIClient: @unchecked Sendable {
    private let config: APIConfig
    private let session: URLSession

    public init(config: APIConfig = APIConfig(), session: URLSession = .shared) {
        self.config = config
        self.session = session
    }

    private func get<T: Decodable>(_ path: String, query: [URLQueryItem]) async throws -> T {
        var components = URLComponents(url: config.baseURL.appendingPathComponent(path),
                                       resolvingAgainstBaseURL: false)
        components?.queryItems = query
        guard let url = components?.url else { throw APIError.badURL }
        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw APIError.http(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }

    public func fetchWeather(city: String, unit: String = "c") async throws -> WeatherSnapshot {
        try await get("v1/weather", query: [
            .init(name: "city", value: city), .init(name: "unit", value: unit),
        ])
    }

    public func fetchForecast(city: String) async throws -> Forecast {
        try await get("v1/forecast", query: [.init(name: "city", value: city)])
    }

    public func searchCities(_ q: String, limit: Int = 8) async throws -> [CitySearchResult] {
        struct Wrapper: Decodable { let results: [CitySearchResult] }
        let wrapper: Wrapper = try await get("v1/cities/search", query: [
            .init(name: "q", value: q), .init(name: "limit", value: String(limit)),
        ])
        return wrapper.results
    }
}
