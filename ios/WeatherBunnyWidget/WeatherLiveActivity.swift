import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

// MARK: - App Intents (iOS 17+)

/// Refresh in the background — does NOT open the app; pulls /v1/weather
/// and updates the live activity.
struct RefreshWeatherIntent: AppIntent {
    static var title: LocalizedStringResource = "刷新天气"
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        for activity in Activity<WeatherActivityAttributes>.activities {
            if let snapshot = try? await LiveActivityAPI.fetch(city: activity.attributes.city) {
                await activity.update(ActivityContent(state: snapshot, staleDate: nil))
            }
        }
        return .result()
    }
}

/// Deep-link into the city screen.
struct OpenCityIntent: AppIntent {
    static var title: LocalizedStringResource = "查看城市"
    static var openAppWhenRun: Bool = true

    @Parameter(title: "City")
    var city: String

    init() {}
    init(city: String) {
        self.city = city
    }

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(URL(string: "weatherbunny://city/\(city)")!))
    }
}

enum LiveActivityAPI {
    static func fetch(city: String) async throws -> WeatherActivityAttributes.ContentState {
        var components = URLComponents(string: "http://localhost:8000/v1/weather")!
        components.queryItems = [.init(name: "city", value: city)]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        struct Resp: Decodable {
            struct Outfit: Decodable { let title_zh: String }
            let temp: Double
            let condition: String
            let outfit: Outfit
        }
        let resp = try JSONDecoder().decode(Resp.self, from: data)
        let rainAlert = ["rain", "storm"].contains(resp.condition) ? "记得带伞 ☔️" : nil
        return .init(temp: Int(resp.temp.rounded()), condition: resp.condition,
                     outfitTitle: resp.outfit.title_zh, rainAlert: rainAlert)
    }
}

// MARK: - Live Activity / Dynamic Island

struct WeatherLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WeatherActivityAttributes.self) { context in
            LockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Text("🐰")
                        VStack(alignment: .leading) {
                            Text(context.attributes.city).font(.caption2)
                            Text("\(context.state.temp)°").font(.title2.bold())
                        }
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if let alert = context.state.rainAlert {
                        Text(alert).font(.caption.bold()).foregroundStyle(.cyan)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text("🧥 \(context.state.outfitTitle)").font(.footnote)
                        Spacer()
                        Button(intent: RefreshWeatherIntent()) {
                            Image(systemName: "arrow.clockwise")
                        }
                        .buttonStyle(.bordered)
                        Button(intent: OpenCityIntent(city: context.attributes.city)) {
                            Image(systemName: "arrow.up.right.square")
                        }
                        .buttonStyle(.bordered)
                    }
                }
            } compactLeading: {
                Image(systemName: symbolName(context.state.condition))
            } compactTrailing: {
                Text("\(context.state.temp)°").font(.caption.bold())
            } minimal: {
                Image(systemName: symbolName(context.state.condition))
            }
            .widgetURL(URL(string: "weatherbunny://city/\(context.attributes.city)"))
        }
    }
}

struct LockScreenView: View {
    let context: ActivityViewContext<WeatherActivityAttributes>

    var body: some View {
        HStack(spacing: 12) {
            Text("🐰").font(.largeTitle)
            VStack(alignment: .leading, spacing: 2) {
                Text(context.attributes.city).font(.caption)
                Text("\(context.state.temp)°").font(.title.bold())
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(context.state.outfitTitle).font(.footnote)
                if let alert = context.state.rainAlert {
                    Text(alert).font(.caption2).foregroundStyle(.cyan)
                }
            }
        }
        .padding()
        .activityBackgroundTint(Color(red: 0.42, green: 0.29, blue: 0.9))
        .foregroundStyle(.white)
    }
}

func symbolName(_ condition: String) -> String {
    switch condition {
    case "clear": return "sun.max.fill"
    case "partly_cloudy": return "cloud.sun.fill"
    case "cloudy": return "cloud.fill"
    case "rain": return "cloud.rain.fill"
    case "storm": return "cloud.bolt.rain.fill"
    case "snow": return "cloud.snow.fill"
    default: return "cloud.fog.fill"
    }
}
