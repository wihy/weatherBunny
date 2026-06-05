import Foundation
import WatchConnectivity
import WeatherBunnyCore

/// Pushes the latest weather snapshot to the watch via application context.
final class PhoneSessionManager: NSObject, ObservableObject {
    static let shared = PhoneSessionManager()

    private override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func push(snapshot: WeatherSnapshot) {
        guard WCSession.isSupported(),
              WCSession.default.activationState == .activated else { return }
        let payload = WatchPayload(snapshot: snapshot)
        try? WCSession.default.updateApplicationContext(payload.applicationContext)
    }
}

extension PhoneSessionManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState,
                 error: Error?) {}
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
}
