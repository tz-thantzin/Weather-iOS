//
//  WeatherViewModel.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//
import Combine
import Foundation

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var weather: WeatherData?
    @Published var forecast: Forecast?
    /// What is typed in the search field.
    @Published var city: String = ""
    @Published var isLoading: Bool = false
    @Published var error: WeatherError?
    /// Current weather for the listed cities, by name. A city that fails to load has none.
    @Published var readings: [String: WeatherData] = [:]

    /// The first one opens at launch.
    let cities = ["Yangon", "Bangkok", "Singapore", "Tokyo", "Seoul", "London"]

    private let repository: WeatherRepository
    /// What was asked for. `city` may hold half-typed text while this is on screen.
    private var query = ""
    private var searchTask: Task<Void, Never>?
    
    init(repository: WeatherRepository) {
        self.repository = repository
    }

    var otherCities: [String] {
        cities.filter { $0 != weather?.cityName }
    }
    
    func start() async {
        guard query.isEmpty else { return }
        show(cities[0])
        await loadCities()
    }
    
    func searchCity() {
        let name = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        city = ""
        show(name)
    }
    
    func show(_ name: String) {
        query = name
        weather = nil
        forecast = nil
        error = nil
        isLoading = true
        searchTask?.cancel()
        searchTask = Task { await fetchWeather() }
    }
    
    func refresh() async {
        async let current: Void = fetchWeather()
        async let others: Void = loadCities()
        _ = await (current, others)
    }
    
    private func fetchWeather() async {
        guard !query.isEmpty else { return }
        let name = query
        isLoading = true
        error = nil
        
        do {
            // Without a forecast the current weather is still worth showing.
            async let points = try? repository.getForecast(for: name)
            let data = try await repository.getWeather(for: name)
            let steps = await points
            // A newer search has taken over, so its result is the one to show.
            guard !Task.isCancelled, name == query else { return }
            weather = data
            forecast = steps.map { Forecast(current: data, points: $0) }
        } catch {
            guard !Task.isCancelled, name == query else { return }
            weather = nil
            forecast = nil
            self.error = error as? WeatherError ?? .unavailable
        }
        
        isLoading = false
    }

    private func loadCities() async {
        await withTaskGroup(of: (String, WeatherData?).self) { group in
            for name in cities {
                group.addTask { [repository] in (name, try? await repository.getWeather(for: name)) }
            }
            for await (name, reading) in group {
                // A failed refresh keeps the last reading.
                if let reading { readings[name] = reading }
            }
        }
    }
}
