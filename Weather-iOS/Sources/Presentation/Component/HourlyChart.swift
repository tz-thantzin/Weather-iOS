//
//  HourlyChart.swift
//  Weather-iOS
//

import Charts
import SwiftUI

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
                        .foregroundStyle(Color.onPanel)
                }
                .accessibilityLabel(timeLabel(at: index))
                .accessibilityValue(hour.temperature.spokenDegrees)
        }
        .foregroundStyle(Color.onPanel)
        .chartXScale(domain: 0...max(hours.count - 1, 1), range: .plotDimension(padding: 16))
        .chartYScale(domain: .automatic(includesZero: false), range: .plotDimension(startPadding: 10, endPadding: 28))
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: Array(hours.indices)) { value in
                AxisValueLabel(anchor: .top, collisionResolution: .disabled) {
                    if let index = value.as(Int.self) {
                        Text(timeLabel(at: index))
                            .font(.caption2)
                            .foregroundStyle(Color.onPanelSecondary)
                    }
                }
            }
        }
        .frame(height: 128)
        // Labels overlap at anything bigger
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func timeLabel(at index: Int) -> String {
        index == 0 ? "Now" : weather.localTime(hours[index].date)
    }
}
