import Foundation

struct Place: Decodable, Equatable, Sendable {
    let name: String
    let country: String?
    let latitude: Double
    let longitude: Double

    var title: String { [name, country].compactMap(\.self).joined(separator: ", ") }
}

/// The answer of https://api.open-meteo.com/v1/forecast for the fields in `WeatherService`.
struct Forecast: Decodable, Sendable {
    struct Current: Decodable, Sendable {
        let temperature: Double
        let feelsLike: Double
        let humidity: Double
        let wind: Double
        let weatherCode: Int

        private enum CodingKeys: String, CodingKey {
            case temperature = "temperature_2m"
            case feelsLike = "apparent_temperature"
            case humidity = "relative_humidity_2m"
            case wind = "wind_speed_10m"
            case weatherCode = "weather_code"
        }
    }

    /// One list for each value, with one entry for each day.
    struct Daily: Decodable, Sendable {
        let time: [String]
        let weatherCode: [Int]
        let min: [Double]
        let max: [Double]

        private enum CodingKeys: String, CodingKey {
            case time
            case weatherCode = "weather_code"
            case min = "temperature_2m_min"
            case max = "temperature_2m_max"
        }
    }

    struct Day: Identifiable, Sendable {
        /// The date as yyyy-MM-dd, in the time zone of the place.
        let id: String
        let condition: Condition
        let min: Double
        let max: Double

        var date: Date? { try? Date(id, strategy: .iso8601.year().month().day()) }
    }

    let current: Current
    let daily: Daily

    var days: [Day] {
        let count = [daily.time.count, daily.weatherCode.count, daily.min.count, daily.max.count].min() ?? 0
        return (0..<count).map {
            Day(
                id: daily.time[$0],
                condition: Condition(code: daily.weatherCode[$0]),
                min: daily.min[$0],
                max: daily.max[$0]
            )
        }
    }
}

/// Weather from a WMO weather code, https://open-meteo.com/en/docs
struct Condition: Sendable {
    let text: String
    let symbol: String

    init(code: Int) {
        (text, symbol) = switch code {
        case 0: ("Clear sky", "sun.max.fill")
        case 1, 2: ("Partly cloudy", "cloud.sun.fill")
        case 3: ("Cloudy", "cloud.fill")
        case 45, 48: ("Fog", "cloud.fog.fill")
        case 51...57: ("Drizzle", "cloud.drizzle.fill")
        case 61...67, 80...82: ("Rain", "cloud.rain.fill")
        case 71...77, 85, 86: ("Snow", "cloud.snow.fill")
        case 95...99: ("Thunderstorm", "cloud.bolt.rain.fill")
        default: ("Unknown", "questionmark.circle")
        }
    }
}
