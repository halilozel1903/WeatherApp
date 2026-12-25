import Foundation

enum WeatherError: LocalizedError {
    case cityNotFound(String)
    case badResponse

    var errorDescription: String? {
        switch self {
        case .cityNotFound(let city): "No place is called \"\(city)\"."
        case .badResponse: "The weather service did not answer as expected."
        }
    }
}

/// Finds cities and reads their weather from Open-Meteo, which needs no key.
struct WeatherService: Sendable {
    func place(named city: String) async throws -> Place {
        struct Response: Decodable { let results: [Place]? }
        let response: Response = try await get("https://geocoding-api.open-meteo.com/v1/search", [
            "name": city, "count": "1", "language": "en",
        ])
        guard let place = response.results?.first else { throw WeatherError.cityNotFound(city) }
        return place
    }

    func forecast(for place: Place) async throws -> Forecast {
        try await get("https://api.open-meteo.com/v1/forecast", [
            "latitude": "\(place.latitude)",
            "longitude": "\(place.longitude)",
            "current": "temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code",
            "daily": "weather_code,temperature_2m_min,temperature_2m_max",
            "timezone": "auto",
        ])
    }

    private func get<Response: Decodable>(_ address: String, _ query: [String: String]) async throws -> Response {
        guard var components = URLComponents(string: address) else { throw WeatherError.badResponse }
        components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = components.url else { throw WeatherError.badResponse }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw WeatherError.badResponse }
        return try JSONDecoder().decode(Response.self, from: data)
    }
}
