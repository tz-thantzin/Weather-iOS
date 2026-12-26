//
//  SampleWeatherRepository.swift
//  Weather-iOS
//

#if DEBUG
import Foundation

/// Made-up readings for previews, UI tests and screenshots.
struct SampleWeatherRepository: WeatherRepository {

    /// 9:41 in Yangon on 26 December 2026.
    static let now = Date(timeIntervalSince1970: 1_798_254_660)

    private static let places: [String: Place] = [
        "yangon": Place(
            name: "Yangon", hoursFromUTC: 6.5, temperature: 28, feelsLike: 31, humidity: 74, wind: 3,
            description: "light rain", icon: "10d", sunrise: 6.55, sunset: 17.63, swing: 4.5,
            days: [(0, "10d", 0.6), (1, "02d", 0.1), (1.5, "01d", 0), (0.5, "03d", 0.2), (-1, "10d", 0.7)]
        ),
        "bangkok": Place(
            name: "Bangkok", hoursFromUTC: 7, temperature: 31, feelsLike: 35, humidity: 58, wind: 2,
            description: "clear sky", icon: "01d", sunrise: 6.65, sunset: 17.95, swing: 5,
            days: [(0, "01d", 0), (0.5, "01d", 0), (1, "02d", 0.1), (0, "03d", 0.2), (-1, "10d", 0.5)]
        ),
        "singapore": Place(
            name: "Singapore", hoursFromUTC: 8, temperature: 29, feelsLike: 33, humidity: 83, wind: 4,
            description: "thunderstorm", icon: "11d", sunrise: 7.07, sunset: 19.12, swing: 2.8,
            days: [(0, "11d", 0.9), (-0.5, "11d", 0.8), (0, "10d", 0.7), (0.5, "09d", 0.4), (0.5, "03d", 0.2)]
        ),
        "tokyo": Place(
            name: "Tokyo", hoursFromUTC: 9, temperature: 10, feelsLike: 8, humidity: 52, wind: 5,
            description: "few clouds", icon: "02d", sunrise: 6.82, sunset: 16.55, swing: 4.2,
            days: [(0, "02d", 0), (1, "01d", 0), (-1, "03d", 0.2), (-2.5, "10d", 0.8), (-1, "02d", 0.1)]
        ),
        "seoul": Place(
            name: "Seoul", hoursFromUTC: 9, temperature: -3, feelsLike: -8, humidity: 40, wind: 4,
            description: "clear sky", icon: "01d", sunrise: 7.75, sunset: 17.33, swing: 4,
            days: [(0, "01d", 0), (1, "01d", 0), (2, "02d", 0), (1, "13d", 0.6), (-2, "13d", 0.4)]
        ),
        "london": Place(
            name: "London", hoursFromUTC: 0, temperature: 6, feelsLike: 3, humidity: 88, wind: 7,
            description: "mist", icon: "50n", sunrise: 8.1, sunset: 15.95, swing: 2.4,
            days: [(0, "50d", 0.2), (1, "04d", 0.3), (2, "10d", 0.8), (1, "10d", 0.6), (-1, "02d", 0.1)]
        ),
        "oslo": Place(
            name: "Oslo", hoursFromUTC: 1, temperature: -12, feelsLike: -19, humidity: 79, wind: 6,
            description: "snow", icon: "13n", sunrise: 9.3, sunset: 15.25, swing: 2.6,
            days: [(0, "13d", 0.9), (1, "13d", 0.7), (3, "04d", 0.3), (2, "02d", 0), (-1, "01d", 0)]
        )
    ]

    func getWeather(for city: String) async throws -> WeatherData {
        try place(city).weather
    }

    func getForecast(for city: String) async throws -> [ForecastPoint] {
        try place(city).forecast
    }

    private func place(_ city: String) throws -> Place {
        guard let place = Self.places[city.lowercased()] else {
            throw WeatherError.cityNotFound(city)
        }
        return place
    }
}

private struct Place {
    let name: String
    let hoursFromUTC: Double
    let temperature: Double
    let feelsLike: Double
    let humidity: Int
    let wind: Double
    let description: String
    let icon: String
    /// Local time in hours.
    let sunrise: Double
    let sunset: Double
    /// Degrees between the day's average and its extremes.
    let swing: Double
    let days: [(change: Double, icon: String, rainChance: Double)]

    private var timeZone: TimeZone { TimeZone(secondsFromGMT: Int(hoursFromUTC * 3600)) ?? .current }

    private var midnight: Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.startOfDay(for: SampleWeatherRepository.now)
    }

    var weather: WeatherData {
        WeatherData(
            cityName: name, temperature: temperature, feelsLike: feelsLike, humidity: humidity,
            windSpeed: wind, description: description, icon: icon, date: SampleWeatherRepository.now,
            sunrise: midnight.addingTimeInterval(sunrise * 3600),
            sunset: midnight.addingTimeInterval(sunset * 3600), timeZone: timeZone
        )
    }

    /// The service reports at 0:00, 3:00, 6:00 UTC and so on.
    var forecast: [ForecastPoint] {
        let step: TimeInterval = 3 * 3600
        let now = SampleWeatherRepository.now
        let first = (now.timeIntervalSince1970 / step).rounded(.up) * step
        return (0..<40).map { index in
            let date = Date(timeIntervalSince1970: first + Double(index) * step)
            let hours = date.timeIntervalSince(midnight) / 3600
            let day = days[min(Int(hours / 24), days.count - 1)]
            let change = warmth(at: hours) - warmth(at: now.timeIntervalSince(midnight) / 3600)
            return ForecastPoint(
                date: date, temperature: temperature + change + day.change,
                icon: day.icon, rainChance: day.rainChance
            )
        }
    }

    /// Warmest at 15:00, coldest at 3:00.
    private func warmth(at hour: Double) -> Double {
        swing * cos((hour - 15) / 24 * 2 * .pi)
    }
}
#endif
