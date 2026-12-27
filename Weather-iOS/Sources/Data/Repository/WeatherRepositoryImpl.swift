//
//  WeatherRepositoryImpl.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//

import Foundation

final class WeatherRepositoryImpl: WeatherRepository {

    private let service = WeatherService()

    func getWeather(for city: String) async throws -> WeatherData {
        do {
            return WeatherData(try await service.fetchWeather(for: city))
        } catch {
            throw WeatherError(error, city: city)
        }
    }

    func getForecast(for city: String) async throws -> [ForecastPoint] {
        do {
            return try await service.fetchForecast(for: city).list.map(ForecastPoint.init)
        } catch {
            throw WeatherError(error, city: city)
        }
    }
}

// MARK: - Mapping

private extension WeatherData {
    init(_ response: WeatherResponse) {
        self.init(
            cityName: response.name,
            temperature: response.main.temp,
            feelsLike: response.main.feelsLike,
            humidity: response.main.humidity,
            windSpeed: response.wind?.speed,
            description: response.weather.first?.description ?? "",
            icon: response.weather.first?.icon ?? "",
            date: response.dt.map(Date.init(timeIntervalSince1970:)) ?? .now,
            sunrise: response.sys?.sunrise.map(Date.init(timeIntervalSince1970:)),
            sunset: response.sys?.sunset.map(Date.init(timeIntervalSince1970:)),
            timeZone: response.timezone.flatMap(TimeZone.init(secondsFromGMT:)) ?? .current
        )
    }
}

private extension ForecastPoint {
    init(_ step: ForecastResponse.Step) {
        self.init(
            date: Date(timeIntervalSince1970: step.dt),
            temperature: step.main.temp,
            icon: step.weather.first?.icon ?? "",
            rainChance: step.pop ?? 0
        )
    }
}
