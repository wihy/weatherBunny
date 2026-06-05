import Foundation

/// Payload pushed from the phone to the watch via
/// `WCSession.updateApplicationContext` — plist-safe types only.
public struct WatchPayload: Equatable, Sendable {
    public let city: String
    public let tempC: Double
    public let condition: Condition
    public let outfitTitle: String
    public let outfitItems: [String]
    public let isDay: Bool
    public let updatedAt: Date

    public init(city: String, tempC: Double, condition: Condition,
                outfitTitle: String, outfitItems: [String],
                isDay: Bool, updatedAt: Date = Date()) {
        self.city = city
        self.tempC = tempC
        self.condition = condition
        self.outfitTitle = outfitTitle
        self.outfitItems = outfitItems
        self.isDay = isDay
        self.updatedAt = updatedAt
    }

    public init(snapshot: WeatherSnapshot, updatedAt: Date = Date()) {
        self.init(city: snapshot.city, tempC: snapshot.temp,
                  condition: snapshot.condition,
                  outfitTitle: snapshot.outfit.titleZh,
                  outfitItems: snapshot.outfit.items,
                  isDay: snapshot.isDay, updatedAt: updatedAt)
    }

    public var applicationContext: [String: Any] {
        [
            "city": city,
            "temp_c": tempC,
            "condition": condition.rawValue,
            "outfit_title": outfitTitle,
            "outfit_items": outfitItems,
            "is_day": isDay,
            "updated_at": updatedAt.timeIntervalSince1970,
        ]
    }

    public init?(applicationContext: [String: Any]) {
        guard let city = applicationContext["city"] as? String,
              let temp = applicationContext["temp_c"] as? Double,
              let raw = applicationContext["condition"] as? String,
              let condition = Condition(rawValue: raw),
              let title = applicationContext["outfit_title"] as? String
        else { return nil }
        let items = applicationContext["outfit_items"] as? [String] ?? []
        let isDay = applicationContext["is_day"] as? Bool ?? true
        let ts = applicationContext["updated_at"] as? TimeInterval ?? 0
        self.init(city: city, tempC: temp, condition: condition,
                  outfitTitle: title, outfitItems: items, isDay: isDay,
                  updatedAt: Date(timeIntervalSince1970: ts))
    }
}
