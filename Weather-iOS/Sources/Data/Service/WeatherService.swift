//
//  WeatherService.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//
import Alamofire
import Foundation

class WeatherService {
    func fetchWeather(for city: String) async throws -> WeatherResponse {
        try await fetch(APIConstants.baseURL, city: city)
    }

    func fetchForecast(for city: String) async throws -> ForecastResponse {
        try await fetch(APIConstants.forecastURL, city: city)
    }

    private func fetch<Response: Decodable & Sendable>(_ url: String, city: String) async throws -> Response {
        let parameters: [String: String] = [
            "q": city,
            "appid": APIConstants.apiKey,
            "units": APIConstants.units
        ]
        
        // Alamofire async + serializingDecodable automatically decodes in background
        let response = AF.request(url, parameters: parameters)
            .validate()
            .serializingDecodable(Response.self)
        
        return try await response.value
    }
}
