//
//  WeatherData.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//
import Foundation

struct WeatherData: Identifiable {
    let id = UUID()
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

    /// "Light rain", from the service's "light rain".
    var conditionName: String {
        description.prefix(1).uppercased() + description.dropFirst()
    }

    /// The time in the city, as "17:38".
    func clock(_ date: Date) -> String {
        date.formatted(Date.VerbatimFormatStyle(
            format: "\(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)",
            timeZone: timeZone, calendar: Calendar(identifier: .gregorian)
        ))
    }
}

