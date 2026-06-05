import SwiftUI
import WeatherBunnyCore
import WidgetKit

struct WeatherEntry: TimelineEntry {
    let date: Date
    let city: String
    let tempC: Int
    let condition: Condition
    let outfitTitle: String
}

struct WeatherTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: .now, city: "北京", tempC: 22, condition: .clear,
                     outfitTitle: "长袖T恤天")
    }

    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        Task {
            let entry: WeatherEntry
            if let snapshot = try? await WeatherAPIClient().fetchWeather(city: "Beijing") {
                entry = WeatherEntry(date: .now, city: snapshot.city,
                                     tempC: Int(snapshot.temp.rounded()),
                                     condition: snapshot.condition,
                                     outfitTitle: snapshot.outfit.titleZh)
            } else {
                entry = placeholder(in: context)
            }
            completion(Timeline(entries: [entry],
                                policy: .after(.now.addingTimeInterval(30 * 60))))
        }
    }
}

struct WeatherWidgetView: View {
    let entry: WeatherEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.city).font(.caption.bold())
            Text("\(entry.tempC)°").font(.system(size: 36, weight: .bold, design: .rounded))
            Text("🐰 \(entry.outfitTitle)").font(.caption2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(for: .widget) {
            LinearGradient(colors: [Color(red: 0.21, green: 0.77, blue: 1.0),
                                    Color(red: 0.55, green: 0.42, blue: 1.0)],
                           startPoint: .top, endPoint: .bottom)
        }
        .foregroundStyle(.white)
    }
}

struct WeatherHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WeatherHomeWidget", provider: WeatherTimelineProvider()) {
            WeatherWidgetView(entry: $0)
        }
        .configurationDisplayName("WeatherBunny")
        .description("天气 + 兔兔穿搭建议")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
