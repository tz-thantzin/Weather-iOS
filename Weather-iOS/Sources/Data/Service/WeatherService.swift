//
//  WeatherService.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//

import Alamofire
import Foundation

final class WeatherService {

    func fetchWeather(for city: String) async throws -> WeatherResponse {
        try await fetch("weather", city: city)
    }

    func fetchForecast(for city: String) async throws -> ForecastResponse {
        try await fetch("forecast", city: city)
    }

    private func fetch<Response: Decodable & Sendable>(_ path: String, city: String) async throws -> Response {
        let parameters = [
            "q": city,
            "appid": APIConstants.apiKey,
            "units": APIConstants.units
        ]
        return try await AF.request("\(APIConstants.baseURL)/\(path)", parameters: parameters)
            .validate()
            .serializingDecodable(Response.self)
            .value
    }
}
