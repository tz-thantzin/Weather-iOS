//
//  Weather_iOSUITests.swift
//  Weather-iOSUITests
//
//  Created by Thant Zin on 2025/10/24.
//

import XCTest

final class Weather_iOSUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    private func launchWithSampleWeather() -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-sampleWeather"]
        app.launch()
        return app
    }

    @MainActor
    private func search(_ city: String, in app: XCUIApplication) {
        let field = app.searchFields["Enter city name"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(city + "\n")
    }

    @MainActor
    func testSearchShowsWeather() throws {
        let app = launchWithSampleWeather()
        search("oslo", in: app)

        let reading = app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS %@", "-12 degrees Celsius")
        ).firstMatch
        XCTAssertTrue(reading.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Oslo"].exists)
        XCTAssertTrue(app.staticTexts["Snow"].exists)
        XCTAssertTrue(app.staticTexts["Next five days"].exists)
    }

    @MainActor
    func testTappingAnotherCityShowsItsWeather() throws {
        let app = launchWithSampleWeather()
        XCTAssertTrue(app.staticTexts["Light rain"].waitForExistence(timeout: 5))
        let bangkok = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Bangkok")).firstMatch
        for _ in 0..<4 where !bangkok.isHittable { app.swipeUp() }
        bangkok.tap()
        XCTAssertTrue(app.staticTexts["31 degrees Celsius"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testUnknownCityExplainsWhatToDo() throws {
        let app = launchWithSampleWeather()
        search("Atlantis", in: app)

        let message = app.staticTexts.matching(
            NSPredicate(format: "label BEGINSWITH %@", "No city called “Atlantis”")
        ).firstMatch
        XCTAssertTrue(message.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Try again"].exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
