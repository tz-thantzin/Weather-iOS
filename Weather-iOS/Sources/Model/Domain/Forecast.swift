//
//  Forecast.swift
//  Weather-iOS
//

import Foundation

struct ForecastPoint {
    let date: Date
    let temperature: Double
    let icon: String
    /// From 0 to 1.
    let rainChance: Double
}

struct ForecastDay: Identifiable {
    /// Midnight in the city.
    let id: Date
    let name: String
    let low: Double
    let high: Double
    let rainChance: Double
    let condition: WeatherCondition
}

/// Three-hour steps, arranged the way the screen shows them.
struct Forecast {
    /// Now and the seven steps after it.
    let hours: [ForecastPoint]
    /// Today and the four days after it, in the city's own time.
    let days: [ForecastDay]

    init(current: WeatherData, points: [ForecastPoint]) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = current.timeZone

        let now = ForecastPoint(
            date: current.date, temperature: current.temperature, icon: current.icon, rainChance: 0
        )
        let all = [now] + points.filter { $0.date > current.date }
        hours = Array(all.prefix(8))

        let today = calendar.startOfDay(for: current.date)
        let grouped = Dictionary(grouping: all) { calendar.startOfDay(for: $0.date) }
        days = grouped.keys.sorted().prefix(5).map { day in
            let points = grouped[day] ?? []
            let temperatures = points.map(\.temperature)
            // Early afternoon speaks for the whole day.
            let middle = points.min { first, second in
                abs(first.date.timeIntervalSince(day) - 13 * 3600) < abs(second.date.timeIntervalSince(day) - 13 * 3600)
            }
            return ForecastDay(
                id: day,
                name: day == today ? "Today" : day.formatted(Self.weekday(in: current.timeZone)),
                low: temperatures.min() ?? 0,
                high: temperatures.max() ?? 0,
                rainChance: points.map(\.rainChance).max() ?? 0,
                condition: WeatherCondition(icon: middle?.icon ?? "")
            )
        }
    }

    private static func weekday(in timeZone: TimeZone) -> Date.FormatStyle {
        var style = Date.FormatStyle().weekday(.wide)
        style.timeZone = timeZone
        return style
    }
}
