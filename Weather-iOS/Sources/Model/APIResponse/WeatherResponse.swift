//
//  WeatherResponse.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//
import Foundation


nonisolated struct WeatherResponse: Decodable {
    let name: String
    let main: Main
    let weather: [Weather]
    let wind: Wind?
    let sys: Sun?
    /// When the reading was taken, in seconds since 1970.
    let dt: TimeInterval?
    /// Seconds from UTC.
    let timezone: Int?
}

nonisolated struct ForecastResponse: Decodable {
    let list: [Step]

    struct Step: Decodable {
        let dt: TimeInterval
        let main: Main
        let weather: [Weather]
        /// Chance of rain or snow, from 0 to 1.
        let pop: Double?
    }
}

struct Sun: Decodable {
    let sunrise: TimeInterval?
    let sunset: TimeInterval?
}

struct Main: Decodable {
    let temp: Double
    let feelsLike: Double?
    let humidity: Int

    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case humidity
    }
}

struct Wind: Decodable {
    let speed: Double
}

struct Weather: Decodable {
    let main: String
    let description: String
    let icon: String
}
