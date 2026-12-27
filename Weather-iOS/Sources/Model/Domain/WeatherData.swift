//
//  WeatherData.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//

import Foundation

struct WeatherData {
    let cityName: String
    let temperature: Double
    let feelsLike: Double?
    let humidity: Int
    let windSpeed: Double?
    let description: String
    let icon: String
    let date: Date
    let sunrise: Date?
    let sunset: Date?
    let timeZone: TimeZone
}

extension WeatherData {
    var condition: WeatherCondition { WeatherCondition(icon: icon) }
    var isNight: Bool { icon.hasSuffix("n") }
    var symbol: String { condition.symbol(isNight: isNight) }

    var conditionName: String {
        description.prefix(1).uppercased() + description.dropFirst()
    }

    /// 24-hour time in the city, e.g. "17:38".
    func localTime(_ date: Date) -> String {
        date.formatted(Date.VerbatimFormatStyle(
            format: "\(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)",
            timeZone: timeZone,
            calendar: Calendar(identifier: .gregorian)
        ))
    }
}
