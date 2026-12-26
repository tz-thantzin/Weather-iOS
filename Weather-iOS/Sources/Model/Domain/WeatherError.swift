//
//  WeatherError.swift
//  Weather-iOS
//

import Alamofire
import Foundation

enum WeatherError: LocalizedError, Equatable {
    case cityNotFound(String)
    case invalidAPIKey
    case offline
    case unavailable

    init(_ error: Error, city: String) {
        let networkError = error.asAFError
        if let code = networkError?.responseCode {
            switch code {
            case 400, 404: self = .cityNotFound(city)
            case 401: self = .invalidAPIKey
            default: self = .unavailable
            }
        } else if (networkError?.underlyingError ?? error) is URLError {
            self = .offline
        } else {
            self = .unavailable
        }
    }

    var errorDescription: String? {
        switch self {
        case .cityNotFound(let city):
            return "No city called “\(city)”. Check the spelling, or add the country, like “Paris,\u{00A0}FR”."
        case .invalidAPIKey:
            return "OpenWeather rejected the API key. Set a valid one in APIConstants.swift."
        case .offline:
            return "Can’t reach the weather service. Check your internet connection."
        case .unavailable:
            return "The weather service isn’t responding. Try again in a few minutes."
        }
    }

    /// Asking again for a misspelled city gives the same answer.
    var canRetry: Bool {
        if case .cityNotFound = self { return false }
        return true
    }
}
