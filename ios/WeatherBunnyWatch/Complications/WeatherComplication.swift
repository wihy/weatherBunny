import SwiftUI
import WeatherBunnyCore
import WidgetKit

struct ComplicationEntry: TimelineEntry {
    let date: Date
    let tempC: Int
    let condition: Condition
}

struct ComplicationProvider: TimelineProvider {
    func placeholder(in context: Context) -> ComplicationEntry {
        ComplicationEntry(date: .now, tempC: 22, condition: .clear)
    }

    func getSnapshot(in context: Context, completion: @escaping (ComplicationEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context,
                     completion: @escaping (Timeline<ComplicationEntry>) -> Void) {
        Task {
            let entry: ComplicationEntry
            if let snapshot = try? await WeatherAPIClient().fetchWeather(city: "Beijing") {
                entry = ComplicationEntry(date: .now, tempC: Int(snapshot.temp.rounded()),
                                          condition: snapshot.condition)
            } else {
                entry = placeholder(in: context)
            }
            completion(Timeline(entries: [entry],
                                policy: .after(.now.addingTimeInterval(30 * 60))))
        }
    }
}

struct ComplicationView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ComplicationEntry

    var body: some View {
        switch family {
        case .accessoryInline:
            Text("🐰 \(entry.tempC)°")
        case .accessoryRectangular:
            VStack(alignment: .leading) {
                Text("WeatherBunny").font(.caption2)
                Text("\(entry.tempC)°").font(.title3.bold())
            }
        default:
            ZStack {
                AccessoryWidgetBackground()
                Text("\(entry.tempC)°").font(.headline)
            }
        }
    }
}

struct WeatherComplication: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WeatherComplication", provider: ComplicationProvider()) {
            ComplicationView(entry: $0)
        }
        .configurationDisplayName("WeatherBunny")
        .description("当前温度")
        .supportedFamilies([.accessoryCircular, .accessoryInline, .accessoryRectangular])
    }
}

@main
struct WeatherComplicationBundle: WidgetBundle {
    var body: some Widget {
        WeatherComplication()
    }
}
