//
//  ContentView.swift
//  Weather-iOS
//
//  Created by Thant Zin on 2025/10/24.
//

import SwiftUI

struct ContentView: View {
    @StateObject var viewModel: WeatherViewModel

    @State private var isSearching = false
    @State private var scrollPosition = ScrollPosition(edge: .top)
    @State private var width: CGFloat = 0
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var isWide: Bool { width >= 700 }

    var body: some View {
        NavigationStack {
            ScrollView {
                content
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            .scrollPosition($scrollPosition)
            .scrollEdgeEffectStyle(.hard, for: .top)
            .refreshable { await viewModel.refresh() }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .navigationTitle("Weather")
            .toolbarTitleDisplayMode(verticalSizeClass == .compact ? .inline : .inlineLarge)
            .searchable(text: $viewModel.searchText,
                        isPresented: $isSearching,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Enter city name")
            .onSubmit(of: .search) {
                viewModel.search()
                isSearching = false
                scrollPosition.scrollTo(edge: .top)
            }
        }
        .task { await viewModel.start() }
    }

    // MARK: - Sections

    @ViewBuilder
    private var content: some View {
        if isWide {
            HStack(alignment: .top, spacing: 32) {
                currentWeather
                    .frame(maxWidth: .infinity)
                VStack(spacing: 28) {
                    dailyForecast
                    otherCities
                }
                .frame(maxWidth: .infinity)
            }
        } else {
            VStack(spacing: 28) {
                currentWeather
                dailyForecast
                otherCities
            }
        }
    }

    @ViewBuilder
    private var currentWeather: some View {
        if let error = viewModel.error {
            ErrorMessage(error: error) {
                Task { await viewModel.refresh() }
            }
        } else if let weather = viewModel.weather {
            WeatherDetailView(weather: weather, forecast: viewModel.forecast)
        } else {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.panel)
                .frame(height: 310)
                .overlay { ProgressView().tint(.onPanel) }
        }
    }

    @ViewBuilder
    private var dailyForecast: some View {
        if let days = viewModel.forecast?.days {
            DailyForecast(days: days)
        }
    }

    private var otherCities: some View {
        SectionList(title: "Other cities", items: viewModel.otherCities.map(City.init)) { city in
            Button {
                viewModel.show(city.name)
                isSearching = false
                withAnimation { scrollPosition.scrollTo(edge: .top) }
            } label: {
                CityRow(name: city.name, weather: viewModel.cityWeather[city.name])
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Subviews

private struct City: Identifiable {
    let name: String
    var id: String { name }
}

private struct CityRow: View {
    let name: String
    let weather: WeatherData?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.body.weight(.semibold))
                if let weather {
                    Text(weather.conditionName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            if let weather {
                Image(systemName: weather.symbol)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Text(weather.temperature.degrees)
                    .font(.title3.weight(.medium))
                    .monospacedDigit()
                    .frame(minWidth: 46, alignment: .trailing)
            }
        }
        .frame(minHeight: 60)
        .contentShape(Rectangle())
    }
}

private struct ErrorMessage: View {
    let error: WeatherError
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(error.localizedDescription)
                .fixedSize(horizontal: false, vertical: true)
            if error.canRetry {
                Button("Try again", action: retry)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(.panel)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }
}

#if DEBUG
#Preview {
    ContentView(viewModel: WeatherViewModel(repository: SampleWeatherRepository()))
}
#endif
