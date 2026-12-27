//
//  Weather_iOSUITests.swift
//  Weather-iOSUITests
//
//  Created by Thant Zin on 2025/10/24.
//

import XCTest

@MainActor
final class Weather_iOSUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testSearchShowsWeather() throws {
        let app = launchWithSampleWeather()
        search("oslo", in: app)

        XCTAssertTrue(app.staticTexts["-12 degrees Celsius"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Oslo"].exists)
        XCTAssertTrue(app.staticTexts["Snow"].exists)
        XCTAssertTrue(app.staticTexts["Next five days"].exists)
    }

    func testTappingAnotherCityShowsItsWeather() throws {
        let app = launchWithSampleWeather()
        XCTAssertTrue(app.staticTexts["Light rain"].waitForExistence(timeout: 5))

        let bangkok = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Bangkok")).firstMatch
        for _ in 0..<4 where !bangkok.isHittable { app.swipeUp() }
        bangkok.tap()

        XCTAssertTrue(app.staticTexts["31 degrees Celsius"].waitForExistence(timeout: 5))
    }

    func testUnknownCityExplainsWhatToDo() throws {
        let app = launchWithSampleWeather()
        search("Atlantis", in: app)

        let message = app.staticTexts.matching(
            NSPredicate(format: "label BEGINSWITH %@", "No city called “Atlantis”")
        ).firstMatch
        XCTAssertTrue(message.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Try again"].exists)
    }

    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }

    // MARK: - Helpers

    private func launchWithSampleWeather() -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-sampleWeather"]
        app.launch()
        return app
    }

    private func search(_ city: String, in app: XCUIApplication) {
        let field = app.searchFields["Enter city name"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(city + "\n")
    }
}
