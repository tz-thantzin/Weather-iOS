//
//  Weather_iOSApp.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//

import SwiftUI

@main
struct Weather_iOSApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: WeatherViewModel(repository: Self.repository))
        }
    }

    private static var repository: WeatherRepository {
        #if DEBUG
        // UI tests and screenshots run without the network or an API key.
        if ProcessInfo.processInfo.arguments.contains("-sampleWeather") {
            return SampleWeatherRepository()
        }
        #endif
        return WeatherRepositoryImpl()
    }
}

