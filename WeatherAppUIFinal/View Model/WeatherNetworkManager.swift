//
//  WeatherNetworkManager.swift
//  WeatherApp
//
//  Async/await networking layer using ONLY OpenWeather's free-tier endpoints:
//    - /data/2.5/weather        (Current Weather Data API)
//    - /data/2.5/forecast       (5 Day / 3 Hour Forecast API)
//    - /data/2.5/air_pollution  (Air Pollution API)
//    - /geo/1.0/direct + /reverse (Geocoding API)
//
//  Deliberately avoids /data/3.0/onecall, which requires a separate
//  "One Call by Call" subscription and returns 401 without it.
//


import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL was invalid."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .httpError(let statusCode):
            if statusCode == 401 {
                return "Unauthorized (401). Check that your OpenWeather API key is correct and active — new keys can take up to a couple of hours to activate."
            }
            return "Server returned an error (status code \(statusCode))."
        case .decodingFailed(let error):
            return "Failed to decode weather data: \(error.localizedDescription)"
        }
    }
}

final class WeatherNetworkManager: Sendable {

    static let shared = WeatherNetworkManager()

    /// Replace with your OpenWeather API key.
    /// Get one at https://home.openweathermap.org/api_keys
    private let apiKey = "336cd14bece205e1c085dbf49e82ff1f"

    private let baseURL = "https://api.openweathermap.org"
    private let session: URLSession

    private init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Current Weather (free)

    func fetchCurrentWeather(lat: Double, lon: Double, units: String = "metric") async throws -> CurrentWeatherResponse {
        var components = URLComponents(string: "\(baseURL)/data/2.5/weather")
        components?.queryItems = [
            URLQueryItem(name: "lat", value: "\(lat)"),
            URLQueryItem(name: "lon", value: "\(lon)"),
            URLQueryItem(name: "units", value: units),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else { throw NetworkError.invalidURL }
        return try await performRequest(url: url)
    }

    // MARK: - 5 Day / 3 Hour Forecast (free)

    func fetchForecast(lat: Double, lon: Double, units: String = "metric") async throws -> ForecastResponse {
        var components = URLComponents(string: "\(baseURL)/data/2.5/forecast")
        components?.queryItems = [
            URLQueryItem(name: "lat", value: "\(lat)"),
            URLQueryItem(name: "lon", value: "\(lon)"),
            URLQueryItem(name: "units", value: units),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else { throw NetworkError.invalidURL }
        return try await performRequest(url: url)
    }

    // MARK: - Air Pollution (free)

    func fetchAirQuality(lat: Double, lon: Double) async throws -> AirQualityResponse {
        var components = URLComponents(string: "\(baseURL)/data/2.5/air_pollution")
        components?.queryItems = [
            URLQueryItem(name: "lat", value: "\(lat)"),
            URLQueryItem(name: "lon", value: "\(lon)"),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else { throw NetworkError.invalidURL }
        return try await performRequest(url: url)
    }

    // MARK: - Geocoding: city search (free)

    func searchCities(query: String, limit: Int = 8) async throws -> [GeocodingResult] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }

        var components = URLComponents(string: "\(baseURL)/geo/1.0/direct")
        components?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else { throw NetworkError.invalidURL }
        return try await performRequest(url: url)
    }

    // MARK: - City Search with Weather Details

    func searchCitiesWithWeather(query: String, limit: Int = 8, units: String = "metric") async throws -> [CitySearchResult] {
        let cities = try await searchCities(query: query, limit: limit)
        guard !cities.isEmpty else { return [] }

        return try await withThrowingTaskGroup(of: CitySearchResult.self) { group in
            for city in cities {
                group.addTask {
                    do {
                        let weather = try await self.fetchCurrentWeather(lat: city.lat, lon: city.lon, units: units)
                        let weatherInfo = weather.weather.first
                        let iconCode = weatherInfo?.icon ?? "01d"
                        let symbol = Self.mapIconToSFSymbol(iconCode)
                        
                        // 💡 جلب النص الصريح لحالة الطقس (مثل: Sunny, Clear, Rain, Clouds)
                        let conditionName = weatherInfo?.main ?? "Unknown"
                        
                        return CitySearchResult(
                            geocoding: city,
                            temperature: weather.main.temp,
                            conditionSymbol: symbol,
                            conditionName: conditionName,
                            isLoading: false
                        )
                    } catch {
                        return CitySearchResult(
                            geocoding: city,
                            temperature: nil,
                            conditionSymbol: "cloud.fill",
                            conditionName: "--",
                            isLoading: false
                        )
                    }
                }
            }

            var results: [CitySearchResult] = []
            for try await result in group {
                results.append(result)
            }
            return results
        }
    }

    // MARK: - Reverse Geocoding (free, optional fallback)

    func reverseGeocode(lat: Double, lon: Double) async throws -> [GeocodingResult] {
        var components = URLComponents(string: "\(baseURL)/geo/1.0/reverse")
        components?.queryItems = [
            URLQueryItem(name: "lat", value: "\(lat)"),
            URLQueryItem(name: "lon", value: "\(lon)"),
            URLQueryItem(name: "limit", value: "1"),
            URLQueryItem(name: "appid", value: apiKey)
        ]

        guard let url = components?.url else { throw NetworkError.invalidURL }
        return try await performRequest(url: url)
    }

    // MARK: - Helper Functions

    nonisolated static func mapIconToSFSymbol(_ icon: String) -> String {
        switch icon {
        case "01d": return "sun.max.fill"
        case "01n": return "moon.stars.fill"
        case "02d": return "cloud.sun.fill"
        case "02n": return "cloud.moon.fill"
        case "03d", "03n", "04d", "04n": return "cloud.fill"
        case "09d", "09n": return "cloud.heavyrain.fill"
        case "10d": return "cloud.sun.rain.fill"
        case "10n": return "cloud.moon.rain.fill"
        case "11d", "11n": return "cloud.bolt.rain.fill"
        case "13d", "13n": return "snowflake"
        case "50d", "50n": return "cloud.fog.fill"
        default: return "cloud.fill"
        }
    }

    // MARK: - Generic Request Helper

    private func performRequest<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }
}



