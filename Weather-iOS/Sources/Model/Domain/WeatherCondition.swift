//
//  WeatherCondition.swift
//  Weather-iOS
//

import Foundation

enum WeatherCondition: CaseIterable {
    case clear, fewClouds, clouds, drizzle, rain, thunderstorm, snow, mist

    /// OpenWeather icon codes: two digits for the condition, then "d" or "n".
    init(icon: String) {
        switch icon.prefix(2) {
        case "01": self = .clear
        case "02": self = .fewClouds
        case "09": self = .drizzle
        case "10": self = .rain
        case "11": self = .thunderstorm
        case "13": self = .snow
        case "50": self = .mist
        default: self = .clouds
        }
    }

    var name: String {
        switch self {
        case .clear: "Clear"
        case .fewClouds: "Partly cloudy"
        case .clouds: "Cloudy"
        case .drizzle: "Showers"
        case .rain: "Rain"
        case .thunderstorm: "Thunderstorm"
        case .snow: "Snow"
        case .mist: "Mist"
        }
    }

    /// Name of the matching SF Symbol.
    func symbol(isNight: Bool) -> String {
        switch self {
        case .clear: isNight ? "moon.fill" : "sun.max.fill"
        case .fewClouds: isNight ? "cloud.moon.fill" : "cloud.sun.fill"
        case .clouds: "cloud.fill"
        case .drizzle: "cloud.drizzle.fill"
        case .rain: "cloud.rain.fill"
        case .thunderstorm: "cloud.bolt.fill"
        case .snow: "cloud.snow.fill"
        case .mist: "cloud.fog.fill"
        }
    }
}

extension WeatherData {
    var condition: WeatherCondition { WeatherCondition(icon: icon) }
    var isNight: Bool { icon.hasSuffix("n") }
    var symbol: String { condition.symbol(isNight: isNight) }
}
