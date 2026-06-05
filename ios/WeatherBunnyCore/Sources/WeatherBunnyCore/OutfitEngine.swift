import Foundation

/// 1:1 port of server/app/domain/outfit.py — keep both in sync.
public enum OutfitEngine {
    public static let windyKph: Double = 30

    public static func bunny(for condition: Condition) -> BunnyVariant {
        switch condition {
        case .clear: return .sunny
        case .partlyCloudy, .cloudy, .fog: return .cloudy
        case .rain, .storm: return .rainy
        case .snow: return .snowy
        }
    }

    public static func recommend(tempC: Double, condition: Condition,
                                 windKph: Double = 0, isDay: Bool = true) -> OutfitRecommendation {
        let titleZh: String
        let titleEn: String
        var items: [String]

        switch tempC {
        case ...0:
            titleZh = "厚羽绒服天"; titleEn = "Heavy down jacket day"
            items = ["羽绒服", "围巾", "手套", "毛线帽"]
        case ...10:
            titleZh = "外套天"; titleEn = "Coat day"
            items = ["外套", "长裤", "薄围巾"]
        case ...18:
            titleZh = "薄外套天"; titleEn = "Light jacket day"
            items = ["薄外套", "长袖", "长裤"]
        case ...25:
            titleZh = "长袖T恤天"; titleEn = "Long sleeve day"
            items = ["长袖或T恤", "休闲裤"]
        default:
            titleZh = "短袖短裤天"; titleEn = "Shorts day"
            items = ["短袖", "短裤", "防晒霜"]
        }

        if condition == .rain || condition == .storm { items.append("雨伞") }
        if condition == .snow { items.append("保暖靴") }
        if windKph >= windyKph { items.append("防风外套") }
        if !isDay { items.append("夜间反光挂饰") }

        return OutfitRecommendation(bunnyVariant: bunny(for: condition),
                                    titleZh: titleZh, titleEn: titleEn, items: items)
    }
}
