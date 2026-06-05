import Foundation
import WatchConnectivity
import WeatherBunnyCore

/// Cache-first provider: serve the last application context pushed by the
/// phone; fall back to direct network fetch when there is none.
final class WatchConnectivityProvider: NSObject, WatchWeatherProviding, ObservableObject {
    static let shared = WatchConnectivityProvider()

    @Published private(set) var cached: WatchPayload?
    private let fallback = WatchDataProvider()

    private override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
        cached = WatchPayload(applicationContext: WCSession.default.receivedApplicationContext)
    }

    func fetch(city: String) async -> WatchPayload? {
        if let cached, cached.updatedAt.timeIntervalSinceNow > -60 * 60 {
            return cached
        }
        return await fallback.fetch(city: city) ?? cached
    }
}

extension WatchConnectivityProvider: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState,
                 error: Error?) {}

    func session(_ session: WCSession,
                 didReceiveApplicationContext applicationContext: [String: Any]) {
        DispatchQueue.main.async {
            self.cached = WatchPayload(applicationContext: applicationContext)
        }
    }
}
