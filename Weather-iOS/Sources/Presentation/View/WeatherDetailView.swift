//
//  WeatherDetailView.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//
import SwiftUI

/// The weather now: a panel with the temperature and the hours ahead, then the readings.
struct WeatherDetailView: View {
    let weather: WeatherData
    let forecast: Forecast?

    @ScaledMetric(relativeTo: .largeTitle) private var temperatureSize = 76
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize = 46

    var body: some View {
        VStack(spacing: 20) {
            panel
            readings
        }
    }

    private var panel: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(weather.cityName)
                        .font(.title2.weight(.semibold))
                        .accessibilityAddTraits(.isHeader)
                    Text(weather.conditionName)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer(minLength: 12)
                Image(systemName: weather.symbol)
                    .font(.system(size: min(symbolSize, 64)))
                    .symbolRenderingMode(.hierarchical)
                    .accessibilityHidden(true)
            }

            // Large text moves the details below the temperature.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .lastTextBaseline, spacing: 12) {
                    temperature
                    details
                }
                VStack(alignment: .leading, spacing: 4) {
                    temperature
                    details
                }
            }

            if let forecast {
                HourlyChart(hours: forecast.hours, weather: weather)
                    .padding(.top, 8)
            }
        }
        .foregroundStyle(.white)
        .padding(16)
        .background(Color.panel, in: .rect(cornerRadius: 16, style: .continuous))
    }

    private var temperature: some View {
        Text(weather.temperature.degrees)
            .font(.system(size: min(temperatureSize, 110), weight: .semibold))
            .lineLimit(1)
            .accessibilityLabel("\(Int(weather.temperature.rounded())) degrees Celsius")
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let feelsLike = weather.feelsLike {
                Text("Feels like \(feelsLike.degrees)")
            }
            if let today = forecast?.days.first {
                Text("\(today.low.degrees) to \(today.high.degrees) today")
            }
        }
        .font(.subheadline)
        .foregroundStyle(.white.opacity(0.8))
    }

    private var readings: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                ForEach(readingItems, id: \.name) { item in
                    VStack(alignment: .leading, spacing: 2) {
                        name(of: item)
                        value(of: item)
                    }
                    .fixedSize()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
            VStack(spacing: 8) {
                ForEach(readingItems, id: \.name) { item in
                    HStack {
                        name(of: item)
                        Spacer()
                        value(of: item)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private typealias Reading = (name: String, value: String)

    private var readingItems: [Reading] {
        let items: [Reading?] = [
            ("Humidity", "\(weather.humidity)%"),
            weather.windSpeed.map { ("Wind", "\(Int($0.rounded())) m/s") },
            weather.sunrise.map { ("Sunrise", weather.clock($0)) },
            weather.sunset.map { ("Sunset", weather.clock($0)) }
        ]
        return items.compactMap { $0 }
    }

    private func name(of item: Reading) -> some View {
        Text(item.name)
            .font(.footnote)
            .foregroundStyle(.secondary)
    }

    private func value(of item: Reading) -> some View {
        Text(item.value)
            .font(.body.weight(.semibold))
            .monospacedDigit()
    }
}
