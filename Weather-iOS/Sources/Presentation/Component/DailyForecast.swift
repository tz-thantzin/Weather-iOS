//
//  DailyForecast.swift
//  Weather-iOS
//

import SwiftUI

struct DailyForecast: View {
    let days: [ForecastDay]

    // Every bar uses the same scale so the days can be compared
    private var scale: ClosedRange<Double> {
        let low = days.map(\.low).min() ?? 0
        let high = days.map(\.high).max() ?? 0
        return low...max(high, low + 1)
    }

    var body: some View {
        SectionList(title: "Next five days", items: days) { day in
            DayRow(day: day, scale: scale)
        }
    }
}

// MARK: - Subviews

private struct DayRow: View {
    let day: ForecastDay
    let scale: ClosedRange<Double>

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLargeText: Bool { dynamicTypeSize.isAccessibilitySize }
    private var showsRainChance: Bool { day.rainChance >= 0.1 }
    private var rainChance: String { day.rainChance.formatted(.percent.precision(.fractionLength(0))) }

    var body: some View {
        // Bars don't fit next to large text, so use two lines and drop them
        let layout = isLargeText
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            Text(day.name)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 12) {
                condition
                if isLargeText { Spacer(minLength: 0) }
                temperatures
            }
            .fixedSize(horizontal: !isLargeText, vertical: false)
        }
        .lineLimit(1)
        .padding(.vertical, isLargeText ? 8 : 0)
        .frame(minHeight: 46)
        .accessibilityElement()
        .accessibilityLabel(day.name)
        .accessibilityValue(spokenSummary)
    }

    private var condition: some View {
        HStack(spacing: 6) {
            Image(systemName: day.condition.symbol(isNight: false))
                .frame(minWidth: 26)
            Text(showsRainChance ? rainChance : "")
                .font(.footnote)
                .frame(minWidth: 34, alignment: .leading)
        }
        .foregroundStyle(.secondary)
    }

    private var temperatures: some View {
        HStack(spacing: 8) {
            Text(day.low.degrees)
                .foregroundStyle(.secondary)
                .frame(minWidth: 40, alignment: .trailing)
            if !isLargeText {
                RangeBar(range: day.low...day.high, scale: scale)
                    .frame(width: 72, height: 5)
            }
            Text(day.high.degrees)
                .fontWeight(.medium)
                .frame(minWidth: 40, alignment: .trailing)
        }
        .monospacedDigit()
    }

    private var spokenSummary: String {
        let range = "\(day.condition.name), from \(Int(day.low.rounded())) to \(day.high.spokenDegrees)"
        return showsRainChance ? "\(range), \(rainChance) chance of rain or snow" : range
    }
}

private struct RangeBar: View {
    let range: ClosedRange<Double>
    let scale: ClosedRange<Double>

    var body: some View {
        GeometryReader { proxy in
            let pointsPerDegree = proxy.size.width / (scale.upperBound - scale.lowerBound)
            Capsule()
                .fill(Color(.systemFill))
            Capsule()
                .fill(Color.accentColor)
                .frame(width: max(proxy.size.height, (range.upperBound - range.lowerBound) * pointsPerDegree))
                .offset(x: (range.lowerBound - scale.lowerBound) * pointsPerDegree)
        }
    }
}

struct SectionList<Item: Identifiable, Row: View>: View {
    let title: String
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.bold())
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(items) { item in
                    row(item)
                    if item.id != items.last?.id { Divider() }
                }
            }
        }
    }
}
