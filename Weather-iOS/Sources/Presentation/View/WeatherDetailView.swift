//
//  WeatherDetailView.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//

import SwiftUI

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

    // MARK: - Panel

    private var panel: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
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
        .foregroundStyle(Color.onPanel)
        .padding(16)
        .background(Color.panel, in: .rect(cornerRadius: 16, style: .continuous))
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(weather.cityName)
                    .font(.title2.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)
                Text(weather.conditionName)
                    .font(.subheadline)
                    .foregroundStyle(Color.onPanelSecondary)
            }
            Spacer(minLength: 12)
            Image(systemName: weather.symbol)
                .font(.system(size: min(symbolSize, 64)))
                .symbolRenderingMode(.hierarchical)
                .accessibilityHidden(true)
        }
    }

    private var temperature: some View {
        Text(weather.temperature.degrees)
            .font(.system(size: min(temperatureSize, 110), weight: .semibold))
            .lineLimit(1)
            .accessibilityLabel(weather.temperature.spokenDegrees)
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
        .foregroundStyle(Color.onPanelSecondary)
    }

    // MARK: - Readings

    private typealias Reading = (name: String, value: String)

    private var readingItems: [Reading] {
        var items: [Reading] = [("Humidity", "\(weather.humidity)%")]
        if let windSpeed = weather.windSpeed {
            items.append(("Wind", "\(Int(windSpeed.rounded())) m/s"))
        }
        if let sunrise = weather.sunrise {
            items.append(("Sunrise", weather.localTime(sunrise)))
        }
        if let sunset = weather.sunset {
            items.append(("Sunset", weather.localTime(sunset)))
        }
        return items
    }

    private var readings: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                ForEach(readingItems, id: \.name) { item in
                    VStack(alignment: .leading, spacing: 2) {
                        nameText(item)
                        valueText(item)
                    }
                    .fixedSize()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
            VStack(spacing: 8) {
                ForEach(readingItems, id: \.name) { item in
                    HStack {
                        nameText(item)
                        Spacer()
                        valueText(item)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func nameText(_ item: Reading) -> some View {
        Text(item.name)
            .font(.footnote)
            .foregroundStyle(.secondary)
    }

    private func valueText(_ item: Reading) -> some View {
        Text(item.value)
            .font(.body.weight(.semibold))
            .monospacedDigit()
    }
}
