//
//  WeatherViewModel.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//

import Combine
import Foundation

@MainActor
final class WeatherViewModel: ObservableObject {

    @Published var searchText = ""
    @Published private(set) var weather: WeatherData?
    @Published private(set) var forecast: Forecast?
    @Published private(set) var error: WeatherError?
    @Published private(set) var cityWeather: [String: WeatherData] = [:]

    let cities = ["Yangon", "Bangkok", "Singapore", "Tokyo", "Seoul", "London"]

    var otherCities: [String] {
        cities.filter { $0 != weather?.cityName }
    }

    private let repository: WeatherRepository
    private var currentCity = ""
    private var loadTask: Task<Void, Never>?

    init(repository: WeatherRepository) {
        self.repository = repository
    }

    // MARK: - Actions

    func start() async {
        guard currentCity.isEmpty else { return }
        show(cities[0])
        await loadCities()
    }

    func search() {
        let city = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !city.isEmpty else { return }
        searchText = ""
        show(city)
    }

    func show(_ city: String) {
        currentCity = city
        weather = nil
        forecast = nil
        error = nil
        loadTask?.cancel()
        loadTask = Task { await loadCurrentCity() }
    }

    func refresh() async {
        async let current: Void = loadCurrentCity()
        async let others: Void = loadCities()
        _ = await (current, others)
    }

    // MARK: - Loading

    private func loadCurrentCity() async {
        let city = currentCity
        guard !city.isEmpty else { return }
        error = nil

        do {
            // The forecast is optional, don't fail the whole screen without it
            async let points = try? repository.getForecast(for: city)
            let weather = try await repository.getWeather(for: city)
            let forecast = await points.map { Forecast(current: weather, points: $0) }

            guard isCurrent(city) else { return }
            self.weather = weather
            self.forecast = forecast
        } catch {
            guard isCurrent(city) else { return }
            weather = nil
            forecast = nil
            self.error = error as? WeatherError ?? .unavailable
        }
    }

    // False once the user has moved on to another city
    private func isCurrent(_ city: String) -> Bool {
        !Task.isCancelled && city == currentCity
    }

    private func loadCities() async {
        await withTaskGroup(of: (String, WeatherData?).self) { group in
            for city in cities {
                group.addTask { [repository] in
                    (city, try? await repository.getWeather(for: city))
                }
            }
            for await (city, weather) in group {
                guard let weather else { continue }
                cityWeather[city] = weather
            }
        }
    }
}
