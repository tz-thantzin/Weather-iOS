//
//  DailyForecast.swift
//  Weather-iOS
//

import SwiftUI

/// One line per day. The bars share one scale, so warm and cold days compare at a glance.
struct DailyForecast: View {
    let days: [ForecastDay]

    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let low = days.map(\.low).min() ?? 0
        let high = days.map(\.high).max() ?? 1

        // Large text gets a second line for the figures, and no bars.
        let isLarge = textSize.isAccessibilitySize
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))

        SectionList(title: "Next five days", items: days) { day in
            layout {
                Text(day.name)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 12) {
                    HStack(spacing: 6) {
                        Image(systemName: day.condition.symbol(isNight: false))
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 26)
                        Text(day.rainChance >= 0.1 ? day.rainChance.formatted(.percent.precision(.fractionLength(0))) : "")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 34, alignment: .leading)
                    }
                    if isLarge { Spacer(minLength: 0) }
                    HStack(spacing: 8) {
                        Text(day.low.degrees)
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 40, alignment: .trailing)
                        if !isLarge {
                            RangeBar(range: day.low...day.high, scale: low...max(high, low + 1))
                                .frame(width: 72, height: 5)
                        }
                        Text(day.high.degrees)
                            .fontWeight(.medium)
                            .frame(minWidth: 40, alignment: .trailing)
                    }
                    .monospacedDigit()
                }
                // The day's name gives way first, never the figures.
                .fixedSize(horizontal: !isLarge, vertical: false)
            }
            .lineLimit(1)
            .padding(.vertical, isLarge ? 8 : 0)
            .frame(minHeight: 46)
            .accessibilityElement()
            .accessibilityLabel(day.name)
            .accessibilityValue(summary(of: day))
        }
    }

    private func summary(of day: ForecastDay) -> String {
        let range = "\(day.condition.name), from \(Int(day.low.rounded())) to \(Int(day.high.rounded())) degrees"
        return day.rainChance >= 0.1 ? "\(range), \(Int((day.rainChance * 100).rounded()))% chance of rain or snow" : range
    }
}

private struct RangeBar: View {
    let range: ClosedRange<Double>
    let scale: ClosedRange<Double>

    var body: some View {
        GeometryReader { proxy in
            let point = proxy.size.width / (scale.upperBound - scale.lowerBound)
            Capsule()
                .fill(Color(.systemFill))
            Capsule()
                .fill(Color.accentColor)
                .frame(width: max(proxy.size.height, (range.upperBound - range.lowerBound) * point))
                .offset(x: (range.lowerBound - scale.lowerBound) * point)
        }
    }
}

/// A heading and rows with thin lines between them.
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
