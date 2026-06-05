import Foundation

public enum Condition: String, Codable, CaseIterable, Sendable {
    case clear
    case partlyCloudy = "partly_cloudy"
    case cloudy
    case rain
    case storm
    case snow
    case fog
}

public enum BunnyVariant: String, Codable, Sendable {
    case sunny = "Sunny"
    case cloudy = "Cloudy"
    case rainy = "Rainy"
    case snowy = "Snowy"
}

public struct OutfitRecommendation: Codable, Equatable, Sendable {
    public let bunnyVariant: BunnyVariant
    public let titleZh: String
    public let titleEn: String
    public let items: [String]

    enum CodingKeys: String, CodingKey {
        case bunnyVariant = "bunny_variant"
        case titleZh = "title_zh"
        case titleEn = "title_en"
        case items
    }

    public init(bunnyVariant: BunnyVariant, titleZh: String, titleEn: String, items: [String]) {
        self.bunnyVariant = bunnyVariant
        self.titleZh = titleZh
        self.titleEn = titleEn
        self.items = items
    }
}

public struct WeatherSnapshot: Codable, Equatable, Sendable {
    public let city: String
    public let temp: Double
    public let unit: String
    public let condition: Condition
    public let windKph: Double
    public let isDay: Bool
    public let high: Double?
    public let low: Double?
    public let outfit: OutfitRecommendation

    enum CodingKeys: String, CodingKey {
        case city, temp, unit, condition
        case windKph = "wind_kph"
        case isDay = "is_day"
        case high, low, outfit
    }

    public init(city: String, temp: Double, unit: String = "c", condition: Condition,
                windKph: Double = 0, isDay: Bool = true,
                high: Double? = nil, low: Double? = nil, outfit: OutfitRecommendation) {
        self.city = city
        self.temp = temp
        self.unit = unit
        self.condition = condition
        self.windKph = windKph
        self.isDay = isDay
        self.high = high
        self.low = low
        self.outfit = outfit
    }
}

public struct HourlyPoint: Codable, Equatable, Identifiable, Sendable {
    public var id: String { time }
    public let time: String
    public let tempC: Double
    public let condition: Condition

    enum CodingKeys: String, CodingKey {
        case time
        case tempC = "temp_c"
        case condition
    }

    public init(time: String, tempC: Double, condition: Condition) {
        self.time = time
        self.tempC = tempC
        self.condition = condition
    }
}

public struct DailyPoint: Codable, Equatable, Identifiable, Sendable {
    public var id: String { date }
    public let date: String
    public let highC: Double
    public let lowC: Double
    public let condition: Condition

    enum CodingKeys: String, CodingKey {
        case date
        case highC = "high_c"
        case lowC = "low_c"
        case condition
    }

    public init(date: String, highC: Double, lowC: Double, condition: Condition) {
        self.date = date
        self.highC = highC
        self.lowC = lowC
        self.condition = condition
    }
}

public struct Forecast: Codable, Equatable, Sendable {
    public let city: String
    public let hourly: [HourlyPoint]
    public let daily: [DailyPoint]

    public init(city: String, hourly: [HourlyPoint], daily: [DailyPoint]) {
        self.city = city
        self.hourly = hourly
        self.daily = daily
    }
}

public struct CitySearchResult: Codable, Equatable, Identifiable, Sendable {
    public var id: String { name }
    public let name: String
    public let nameZh: String
    public let country: String

    enum CodingKeys: String, CodingKey {
        case name
        case nameZh = "name_zh"
        case country
    }
}
