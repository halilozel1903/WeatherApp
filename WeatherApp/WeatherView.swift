import SwiftUI

struct WeatherView: View {
    @State private var search = ""
    @State private var isSearching = false
    /// The city of the last search. It is stored, so the app opens with it.
    @AppStorage("city") private var city = "Istanbul"
    @State private var place: Place?
    @State private var forecast: Forecast?
    @State private var error: String?

    private let service = WeatherService()

    var body: some View {
        NavigationStack {
            List {
                if let error {
                    Section {
                        Label(error, systemImage: "exclamationmark.triangle")
                    }
                }
                if let forecast {
                    Section(place?.title ?? "") { CurrentWeather(current: forecast.current) }
                    Section {
                        ForEach(forecast.days) { DayRow(day: $0) }
                    } header: {
                        Text("Next days")
                    } footer: {
                        Text("Weather data by [Open-Meteo.com](https://open-meteo.com)")
                    }
                } else if error == nil {
                    ProgressView().frame(maxWidth: .infinity)
                }
            }
            .navigationTitle(place?.name ?? "Weather")
            .searchable(text: $search, isPresented: $isSearching, prompt: "City")
            .onSubmit(of: .search) {
                let name = search.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { city = name }
                isSearching = false
            }
            .refreshable { await load() }
            .task(id: city) { await load() }
        }
    }

    /// Reads the weather of `city`. The old weather stays on the screen until the new one is here.
    private func load() async {
        do {
            let place = try await service.place(named: city)
            let forecast = try await service.forecast(for: place)
            try Task.checkCancellation()
            (self.place, self.forecast, error) = (place, forecast, nil)
        } catch {
            // A new search cancels the request of the last one.
            if !Task.isCancelled { self.error = error.localizedDescription }
        }
    }
}

private struct CurrentWeather: View {
    let current: Forecast.Current

    var body: some View {
        let condition = Condition(code: current.weatherCode)
        VStack(spacing: 8) {
            Image(systemName: condition.symbol)
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 72))
                .shadow(color: .black.opacity(0.15), radius: 4)
                .accessibilityHidden(true)
            Text(degrees(current.temperature)).font(.system(size: 64, weight: .thin))
            Text(condition.text).font(.headline)
            HStack(spacing: 20) {
                Label("Feels like \(degrees(current.feelsLike))", systemImage: "thermometer.medium")
                Label("\(Int(current.humidity))%", systemImage: "humidity")
                Label("\(Int(current.wind.rounded())) km/h", systemImage: "wind")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

private struct DayRow: View {
    let day: Forecast.Day

    var body: some View {
        HStack {
            Text(day.date?.formatted(style) ?? day.id)
            Spacer()
            Image(systemName: day.condition.symbol)
                .symbolRenderingMode(.multicolor)
                .shadow(color: .black.opacity(0.15), radius: 2)
                .accessibilityLabel(day.condition.text)
            Text(degrees(day.min)).foregroundStyle(.secondary).frame(width: 48, alignment: .trailing)
            Text(degrees(day.max)).frame(width: 48, alignment: .trailing)
        }
        .monospacedDigit()
    }

    /// The date is read as midnight in GMT, so it is written in GMT too.
    private var style: Date.FormatStyle {
        var style = Date.FormatStyle.dateTime.weekday(.wide).day()
        style.timeZone = .gmt
        return style
    }
}

private func degrees(_ temperature: Double) -> String {
    "\(Int(temperature.rounded()))°"
}

#Preview {
    WeatherView()
}
