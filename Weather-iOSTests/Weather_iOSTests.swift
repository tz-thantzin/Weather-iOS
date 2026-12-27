//
//  Weather_iOSTests.swift
//  Weather-iOSTests
//
//  Created by Thant Zin on 2025/10/24.
//

import Alamofire
import Foundation
import Testing
import UIKit
@testable import Weather_iOS

@MainActor
struct WeatherViewModelTests {

    private func waitUntilLoaded(_ viewModel: WeatherViewModel) async throws {
        for _ in 0..<200 where viewModel.weather == nil && viewModel.error == nil {
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    @Test func searchShowsWeatherUnderItsProperName() async throws {
        let viewModel = WeatherViewModel(repository: SampleWeatherRepository())
        viewModel.searchText = " yangon "
        viewModel.search()
        try await waitUntilLoaded(viewModel)

        #expect(viewModel.weather?.cityName == "Yangon")
        #expect(viewModel.forecast?.days.count == 5)
        #expect(viewModel.searchText.isEmpty)
    }

    @Test func failedSearchReplacesTheOldCity() async throws {
        let viewModel = WeatherViewModel(repository: SampleWeatherRepository())
        viewModel.searchText = "Oslo"
        viewModel.search()
        try await waitUntilLoaded(viewModel)
        #expect(viewModel.weather != nil)

        viewModel.searchText = "Nowhere"
        viewModel.search()
        try await waitUntilLoaded(viewModel)
        #expect(viewModel.weather == nil)
        #expect(viewModel.forecast == nil)
        #expect(viewModel.error == .cityNotFound("Nowhere"))
    }

    @Test func refreshAsksForTheShownCityNotHalfTypedText() async throws {
        let viewModel = WeatherViewModel(repository: SampleWeatherRepository())
        viewModel.searchText = "Tokyo"
        viewModel.search()
        try await waitUntilLoaded(viewModel)

        viewModel.searchText = "Lon"
        await viewModel.refresh()
        #expect(viewModel.weather?.cityName == "Tokyo")
        #expect(viewModel.searchText == "Lon")
    }

    @Test func startOpensTheFirstCityAndLoadsTheOthers() async throws {
        let viewModel = WeatherViewModel(repository: SampleWeatherRepository())
        await viewModel.start()
        try await waitUntilLoaded(viewModel)
        #expect(viewModel.weather?.cityName == "Yangon")
        #expect(!viewModel.otherCities.contains("Yangon"))
        #expect(viewModel.cityWeather.count == viewModel.cities.count)
    }

    @Test func missingForecastStillShowsTheWeather() async throws {
        struct NoForecast: WeatherRepository {
            func getWeather(for city: String) async throws -> WeatherData {
                try await SampleWeatherRepository().getWeather(for: city)
            }
            func getForecast(for city: String) async throws -> [ForecastPoint] {
                throw WeatherError.unavailable
            }
        }
        let viewModel = WeatherViewModel(repository: NoForecast())
        viewModel.show("Tokyo")
        try await waitUntilLoaded(viewModel)
        #expect(viewModel.weather?.cityName == "Tokyo")
        #expect(viewModel.forecast == nil)
        #expect(viewModel.error == nil)
    }

    @Test func blankSearchKeepsTheCurrentCity() async throws {
        let viewModel = WeatherViewModel(repository: SampleWeatherRepository())
        viewModel.show("Tokyo")
        try await waitUntilLoaded(viewModel)

        viewModel.searchText = "   "
        viewModel.search()
        #expect(viewModel.weather?.cityName == "Tokyo")
    }
}

struct WeatherErrorTests {

    private func status(_ code: Int) -> AFError {
        .responseValidationFailed(reason: .unacceptableStatusCode(code: code))
    }

    @Test func mapsStatusCodes() {
        #expect(WeatherError(status(404), city: "Xyz") == .cityNotFound("Xyz"))
        #expect(WeatherError(status(401), city: "Xyz") == .invalidAPIKey)
        #expect(WeatherError(status(500), city: "Xyz") == .unavailable)
    }

    @Test func mapsLostConnection() {
        let error = AFError.sessionTaskFailed(error: URLError(.notConnectedToInternet))
        #expect(WeatherError(error, city: "Xyz") == .offline)
    }

    @Test func onlyAMisspelledCityCannotBeRetried() {
        #expect(!WeatherError.cityNotFound("Xyz").canRetry)
        #expect(WeatherError.offline.canRetry)
    }
}

struct WeatherResponseTests {

    @Test func decodesWithoutOptionalReadings() throws {
        let json = #"{"name":"Oslo","main":{"temp":-3.2,"humidity":79},"weather":[]}"#
        let response = try JSONDecoder().decode(WeatherResponse.self, from: Data(json.utf8))
        #expect(response.main.feelsLike == nil)
        #expect(response.wind == nil)
    }

    @Test func decodesFeelsLikeAndWind() throws {
        let json = #"{"name":"Oslo","main":{"temp":1,"feels_like":-4,"humidity":79},"weather":[],"wind":{"speed":6.1}}"#
        let response = try JSONDecoder().decode(WeatherResponse.self, from: Data(json.utf8))
        #expect(response.main.feelsLike == -4)
        #expect(response.wind?.speed == 6.1)
    }
}

struct ForecastTests {

    // 26 December 2026, 22:00 in Bangkok
    private let current = WeatherData(
        cityName: "Bangkok", temperature: 27, feelsLike: nil, humidity: 60, windSpeed: nil,
        description: "clear sky", icon: "01n", date: Date(timeIntervalSince1970: 1_798_297_200),
        sunrise: nil, sunset: nil, timeZone: TimeZone(secondsFromGMT: 7 * 3600)!
    )

    private func points(_ temperatures: [Double]) -> [ForecastPoint] {
        temperatures.enumerated().map { index, temperature in
            ForecastPoint(
                date: current.date.addingTimeInterval(Double(index + 1) * 3 * 3600),
                temperature: temperature, icon: index == 4 ? "10d" : "01d", rainChance: index == 4 ? 0.6 : 0
            )
        }
    }

    @Test func hoursStartWithNow() {
        let forecast = Forecast(current: current, points: points(Array(repeating: 20, count: 40)))
        #expect(forecast.hours.count == 8)
        #expect(forecast.hours.first?.temperature == 27)
    }

    @Test func daysFollowTheCitysOwnMidnight() {
        // 1:00 to 22:00 on Sunday, then 1:00 on Monday
        let forecast = Forecast(current: current, points: points([25, 24, 25, 28, 32, 33, 30, 28, 18]))
        #expect(forecast.days.map(\.name) == ["Today", "Sunday", "Monday"])
        #expect(forecast.days[0].high == 27)
        #expect(forecast.days[1].low == 24)
        #expect(forecast.days[1].high == 33)
        #expect(forecast.days[1].condition == .rain)
        #expect(forecast.days[1].rainChance == 0.6)
        #expect(forecast.days[2].low == 18)
    }

    @Test func neverMoreThanFiveDays() {
        let forecast = Forecast(current: current, points: points(Array(repeating: 20, count: 40)))
        #expect(forecast.days.count == 5)
    }

    @Test func localTimeIsTheCitysOwn() {
        #expect(current.localTime(current.date) == "22:00")
    }

    @Test func decodesTheService() throws {
        let json = """
        {"list": [{
            "dt": 1798297200,
            "main": {"temp": 27.4, "humidity": 60},
            "weather": [{"main": "Rain", "description": "light rain", "icon": "10n"}],
            "pop": 0.35
        }]}
        """
        let step = try #require(try JSONDecoder().decode(ForecastResponse.self, from: Data(json.utf8)).list.first)
        #expect(step.dt == 1_798_297_200)
        #expect(step.main.temp == 27.4)
        #expect(step.pop == 0.35)
    }

    @Test(arguments: WeatherCondition.allCases, [true, false])
    func everyConditionHasASymbol(condition: WeatherCondition, isNight: Bool) {
        #expect(UIImage(systemName: condition.symbol(isNight: isNight)) != nil)
    }
}
