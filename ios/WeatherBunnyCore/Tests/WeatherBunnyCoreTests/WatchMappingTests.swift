import XCTest
@testable import WeatherBunnyCore

final class WatchMappingTests: XCTestCase {
    func testRoundTrip() {
        let payload = WatchPayload(city: "Beijing", tempC: 22, condition: .clear,
                                   outfitTitle: "长袖T恤天", outfitItems: ["长袖或T恤"],
                                   isDay: true, updatedAt: Date(timeIntervalSince1970: 1000))
        let decoded = WatchPayload(applicationContext: payload.applicationContext)
        XCTAssertEqual(decoded, payload)
    }

    func testFromSnapshot() {
        let snapshot = WeatherSnapshot(
            city: "Tokyo", temp: 18, condition: .rain, windKph: 12, isDay: false,
            outfit: OutfitEngine.recommend(tempC: 18, condition: .rain, isDay: false))
        let payload = WatchPayload(snapshot: snapshot, updatedAt: Date(timeIntervalSince1970: 0))
        XCTAssertEqual(payload.city, "Tokyo")
        XCTAssertEqual(payload.condition, .rain)
        XCTAssertTrue(payload.outfitItems.contains("雨伞"))
    }

    func testInvalidContextReturnsNil() {
        XCTAssertNil(WatchPayload(applicationContext: ["city": "X"]))
        XCTAssertNil(WatchPayload(applicationContext: [
            "city": "X", "temp_c": 1.0, "condition": "not-a-condition", "outfit_title": "t",
        ]))
    }
}
