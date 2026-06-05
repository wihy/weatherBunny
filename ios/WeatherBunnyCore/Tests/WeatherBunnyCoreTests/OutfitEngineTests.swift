import XCTest
@testable import WeatherBunnyCore

final class OutfitEngineTests: XCTestCase {
    func testTempBands() {
        XCTAssertEqual(OutfitEngine.recommend(tempC: -5, condition: .clear).titleZh, "厚羽绒服天")
        XCTAssertEqual(OutfitEngine.recommend(tempC: 0, condition: .clear).titleZh, "厚羽绒服天")
        XCTAssertEqual(OutfitEngine.recommend(tempC: 5, condition: .clear).titleZh, "外套天")
        XCTAssertEqual(OutfitEngine.recommend(tempC: 10, condition: .clear).titleZh, "外套天")
        XCTAssertEqual(OutfitEngine.recommend(tempC: 15, condition: .clear).titleZh, "薄外套天")
        XCTAssertEqual(OutfitEngine.recommend(tempC: 25, condition: .clear).titleZh, "长袖T恤天")
        XCTAssertEqual(OutfitEngine.recommend(tempC: 30, condition: .clear).titleZh, "短袖短裤天")
    }

    func testRainAddsUmbrella() {
        XCTAssertTrue(OutfitEngine.recommend(tempC: 20, condition: .rain).items.contains("雨伞"))
        XCTAssertTrue(OutfitEngine.recommend(tempC: 20, condition: .storm).items.contains("雨伞"))
    }

    func testSnowAddsBoots() {
        XCTAssertTrue(OutfitEngine.recommend(tempC: -2, condition: .snow).items.contains("保暖靴"))
    }

    func testWindAddsWindproof() {
        XCTAssertTrue(OutfitEngine.recommend(tempC: 15, condition: .cloudy, windKph: 35).items.contains("防风外套"))
        XCTAssertFalse(OutfitEngine.recommend(tempC: 15, condition: .cloudy, windKph: 10).items.contains("防风外套"))
    }

    func testNightAccessory() {
        XCTAssertTrue(OutfitEngine.recommend(tempC: 20, condition: .clear, isDay: false).items.contains("夜间反光挂饰"))
        XCTAssertFalse(OutfitEngine.recommend(tempC: 20, condition: .clear, isDay: true).items.contains("夜间反光挂饰"))
    }

    func testBunnyVariants() {
        XCTAssertEqual(OutfitEngine.bunny(for: .clear), .sunny)
        XCTAssertEqual(OutfitEngine.bunny(for: .partlyCloudy), .cloudy)
        XCTAssertEqual(OutfitEngine.bunny(for: .cloudy), .cloudy)
        XCTAssertEqual(OutfitEngine.bunny(for: .fog), .cloudy)
        XCTAssertEqual(OutfitEngine.bunny(for: .rain), .rainy)
        XCTAssertEqual(OutfitEngine.bunny(for: .storm), .rainy)
        XCTAssertEqual(OutfitEngine.bunny(for: .snow), .snowy)
    }
}
