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
    let dt: TimeInterval?
    let timezone: Int? // seconds from UTC
}

nonisolated struct ForecastResponse: Decodable {
    let list: [Step]

    struct Step: Decodable {
        let dt: TimeInterval
        let main: Main
        let weather: [Weather]
        let pop: Double? // chance of rain or snow, 0...1
    }
}

nonisolated struct Main: Decodable {
    let temp: Double
    let feelsLike: Double?
    let humidity: Int

    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case humidity
    }
}

nonisolated struct Weather: Decodable {
    let main: String
    let description: String
    let icon: String
}

nonisolated struct Wind: Decodable {
    let speed: Double
}

nonisolated struct Sun: Decodable {
    let sunrise: TimeInterval?
    let sunset: TimeInterval?
}
