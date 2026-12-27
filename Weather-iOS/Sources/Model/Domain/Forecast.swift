//
//  Forecast.swift
//  Weather-iOS
//

import Foundation

struct ForecastPoint {
    let date: Date
    let temperature: Double
    let icon: String
    let rainChance: Double
}

struct ForecastDay: Identifiable {
    let id: Date
    let name: String
    let low: Double
    let high: Double
    let rainChance: Double
    let condition: WeatherCondition
}

struct Forecast {
    let hours: [ForecastPoint]
    let days: [ForecastDay]

    init(current: WeatherData, points: [ForecastPoint]) {
        let now = ForecastPoint(date: current.date,
                                temperature: current.temperature,
                                icon: current.icon,
                                rainChance: 0)
        let upcoming = [now] + points.filter { $0.date > current.date }

        hours = Array(upcoming.prefix(8))
        days = Self.makeDays(from: upcoming, timeZone: current.timeZone)
    }

    // Days are split at midnight in the city, not on the user's phone
    private static func makeDays(from points: [ForecastPoint], timeZone: TimeZone) -> [ForecastDay] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        var weekday = Date.FormatStyle().weekday(.wide)
        weekday.timeZone = timeZone

        let pointsByDay = Dictionary(grouping: points) { calendar.startOfDay(for: $0.date) }
        return pointsByDay.keys.sorted().prefix(5).enumerated().map { index, day in
            let points = pointsByDay[day] ?? []
            let temperatures = points.map(\.temperature)
            return ForecastDay(
                id: day,
                name: index == 0 ? "Today" : day.formatted(weekday),
                low: temperatures.min() ?? 0,
                high: temperatures.max() ?? 0,
                rainChance: points.map(\.rainChance).max() ?? 0,
                condition: WeatherCondition(icon: middayIcon(in: points, of: day))
            )
        }
    }

    private static func middayIcon(in points: [ForecastPoint], of day: Date) -> String {
        let midday = day.addingTimeInterval(13 * 3600)
        let closest = points.min {
            abs($0.date.timeIntervalSince(midday)) < abs($1.date.timeIntervalSince(midday))
        }
        return closest?.icon ?? ""
    }
}
