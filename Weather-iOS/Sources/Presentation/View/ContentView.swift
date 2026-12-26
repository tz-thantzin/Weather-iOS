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

    var body: some View {
        NavigationStack {
            ScrollView {
                content
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
            }
            .scrollPosition($scrollPosition)
            .refreshable { await viewModel.refresh() }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .scrollEdgeEffectStyle(.hard, for: .top)
            .navigationTitle("Weather")
            .toolbarTitleDisplayMode(verticalSizeClass == .compact ? .inline : .inlineLarge)
            .searchable(
                text: $viewModel.city, isPresented: $isSearching,
                placement: .navigationBarDrawer(displayMode: .always), prompt: "Enter city name"
            )
            .onSubmit(of: .search) {
                viewModel.searchCity()
                isSearching = false
                scrollPosition.scrollTo(edge: .top)
            }
        }
        .task { await viewModel.start() }
    }

    @ViewBuilder
    private var content: some View {
        // Landscape and iPad have room for two columns.
        if width >= 700 {
            HStack(alignment: .top, spacing: 32) {
                current
                    .frame(maxWidth: .infinity)
                VStack(spacing: 28) {
                    days
                    cities
                }
                .frame(maxWidth: .infinity)
            }
        } else {
            VStack(spacing: 28) {
                current
                days
                cities
            }
        }
    }

    @ViewBuilder
    private var current: some View {
        if let error = viewModel.error {
            errorMessage(error)
        } else if let weather = viewModel.weather {
            WeatherDetailView(weather: weather, forecast: viewModel.forecast)
        } else {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.panel)
                .frame(height: 310)
                .overlay { ProgressView().tint(.white) }
        }
    }

    @ViewBuilder
    private var days: some View {
        if let days = viewModel.forecast?.days {
            DailyForecast(days: days)
        }
    }

    private var cities: some View {
        SectionList(title: "Other cities", items: viewModel.otherCities.map(City.init)) { city in
            Button {
                viewModel.show(city.name)
                isSearching = false
                withAnimation { scrollPosition.scrollTo(edge: .top) }
            } label: {
                cityRow(city.name, viewModel.readings[city.name])
            }
            .buttonStyle(.plain)
        }
    }

    private func cityRow(_ name: String, _ weather: WeatherData?) -> some View {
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

    private func errorMessage(_ error: WeatherError) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(error.localizedDescription)
                .fixedSize(horizontal: false, vertical: true)
            if error.canRetry {
                Button("Try again") {
                    Task { await viewModel.refresh() }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(.panel)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }
}

private struct City: Identifiable {
    let name: String
    var id: String { name }
}

#if DEBUG
#Preview {
    ContentView(viewModel: WeatherViewModel(repository: SampleWeatherRepository()))
}
#endif
