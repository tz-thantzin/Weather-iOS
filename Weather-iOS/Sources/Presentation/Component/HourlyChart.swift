//
//  HourlyChart.swift
//  Weather-iOS
//

import Charts
import SwiftUI

/// Temperature from now through the next 21 hours. Drawn in white, for the blue panel.
struct HourlyChart: View {
    let hours: [ForecastPoint]
    let weather: WeatherData

    var body: some View {
        Chart(Array(hours.enumerated()), id: \.offset) { index, hour in
            LineMark(x: .value("Time", index), y: .value("Temperature", hour.temperature))
                .interpolationMethod(.monotone)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
            PointMark(x: .value("Time", index), y: .value("Temperature", hour.temperature))
                .symbolSize(index == 0 ? 90 : 30)
                .annotation(position: .top, spacing: 6) {
                    Text(hour.temperature.degrees)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.white)
                }
                .accessibilityLabel(time(index))
                .accessibilityValue("\(Int(hour.temperature.rounded())) degrees Celsius")
        }
        .foregroundStyle(.white)
        .chartXScale(domain: 0...max(hours.count - 1, 1), range: .plotDimension(padding: 16))
        .chartYScale(domain: .automatic(includesZero: false), range: .plotDimension(startPadding: 10, endPadding: 28))
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: Array(hours.indices)) { value in
                AxisValueLabel(anchor: .top, collisionResolution: .disabled) {
                    if let index = value.as(Int.self) {
                        Text(time(index))
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
        }
        .frame(height: 128)
        // Eight columns have no room for larger text.
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func time(_ index: Int) -> String {
        index == 0 ? "Now" : weather.clock(hours[index].date)
    }
}
