import SwiftUI
import WeatherBunnyCore

@main
struct WeatherBunnyApp: App {
    @StateObject private var session = PhoneSessionManager.shared

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .onOpenURL { url in
                    DeepLinkRouter.shared.handle(url)
                }
        }
    }
}

struct RootTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("今天", systemImage: "sun.max.fill") }
            ForecastView()
                .tabItem { Label("预报", systemImage: "chart.xyaxis.line") }
            CitiesView()
                .tabItem { Label("城市", systemImage: "building.2.fill") }
            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape.fill") }
        }
        .tint(WBTheme.violet)
    }
}

final class DeepLinkRouter: ObservableObject {
    static let shared = DeepLinkRouter()
    @Published var requestedCity: String?

    func handle(_ url: URL) {
        // weatherbunny://city/Beijing
        guard url.scheme == "weatherbunny", url.host == "city" else { return }
        requestedCity = url.pathComponents.dropFirst().first
    }
}
