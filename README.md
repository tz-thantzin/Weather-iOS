# Weather iOS

A SwiftUI weather app for checking current conditions, the hours ahead and a five-day forecast in any city. Weather data comes from [OpenWeatherMap](https://openweathermap.org/).

## Screenshots

| Home | Other cities | Dark mode |
| --- | --- | --- |
| <img src="screenshots/home.png" alt="Current weather and forecast for Yangon" width="240" /> | <img src="screenshots/cities.png" alt="Five-day forecast and list of other cities" width="240" /> | <img src="screenshots/dark.png" alt="Weather for Oslo in dark mode" width="240" /> |

## Features

- Search for the weather in any city
- Temperature, feels-like temperature, humidity, wind, sunrise and sunset
- Temperature chart for the hours ahead, in 3-hour steps
- Five-day forecast with daily lows, highs and chance of rain
- Quick access to Yangon, Bangkok, Singapore, Tokyo, Seoul and London
- Times and days shown in the city's own time zone
- Pull to refresh, with clear messages for unknown cities, connection problems and invalid API keys
- Dark mode, and a two-column layout on wide screens

## Requirements

- Xcode 26 or later
- iOS 26.0 or later
- An OpenWeatherMap API key

## Getting started

1. Clone the repository and open the project:

   ```bash
   git clone https://github.com/tz-thantzin/Weather-iOS.git
   cd Weather-iOS
   open Weather-iOS.xcodeproj
   ```

2. Create an API key in your [OpenWeatherMap account](https://home.openweathermap.org/api_keys).

3. Add the key in `Weather-iOS/Sources/Core/Networking/APIConstants.swift`:

   ```swift
   static let apiKey = "YOUR_API_KEY"
   ```

   Keep your key out of version control. Do not commit this change.

4. Select a simulator or device and run the app. Xcode downloads Alamofire through Swift Package Manager.

### Run without an API key

Debug builds can use built-in sample data. In Xcode, open **Product > Scheme > Edit Scheme > Run > Arguments** and add `-sampleWeather` to the launch arguments. Sample data covers the six cities listed above, plus Oslo.

## Architecture

The app follows MVVM, with a repository between the view model and the network.

```text
Weather-iOS/Sources
├── App            App entry point
├── Core           API configuration
├── Data           Weather service and repositories
├── Model          API responses and domain models
└── Presentation   Views, view model, components and theme
```

| Area | Technology |
| --- | --- |
| Interface | SwiftUI, Swift Charts |
| Networking | Alamofire, async/await |
| Tests | Swift Testing, XCTest UI tests |

## Tests

Run all tests in Xcode with **Product > Test** (`Command-U`). The UI tests use sample data.
