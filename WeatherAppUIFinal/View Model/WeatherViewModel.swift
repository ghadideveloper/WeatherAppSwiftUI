//
//  WeatherViewModel.swift
//  WeatherApp
//
//  ObservableObject that drives the entire dashboard: manages CoreLocation,
//  fetches from the FREE current-weather + 5-day/3-hour forecast endpoints,
//  aggregates that raw data into simple Hourly/Daily display models, and
//  handles city search & selection.
//
//  NOTE: public properties/computed values here keep the exact same names
//  used by MainWeatherView, WeatherBottomSheetView, WeatherDetailsGridView,
//  and CitySearchView — those views did not need to change.
//
import Foundation
import CoreLocation
import Combine

enum ForecastSegment: String, CaseIterable {
    case hourly = "Hourly Forecast"
    case weekly = "Weekly Forecast"
}

@MainActor
final class WeatherViewModel: NSObject, ObservableObject {

    // MARK: - Published State

    @Published var cityName: String = "Locating…"
    @Published var currentWeather: CurrentWeatherDisplay?
    @Published var hourly: [HourlyWeather] = []
    @Published var daily: [DailyWeather] = []
    @Published var airQuality: AirQualityEntry?
  @Published var timezoneOffset: Int = 0

    @Published var selectedSegment: ForecastSegment = .hourly
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // Search
    @Published var searchQuery: String = ""
    @Published var searchResults: [CitySearchResult] = []
    @Published var isSearchPresented: Bool = false
    @Published var isSearching: Bool = false

    // Active coordinate
    private(set) var activeCoordinate: CLLocationCoordinate2D?

    // MARK: - Dependencies

    private let networkManager = WeatherNetworkManager.shared
    private let locationManager = CLLocationManager()
    private var searchTask: Task<Void, Never>?

    // MARK: - Init

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    // MARK: - Location

    func requestLocation() {
        let status = locationManager.authorizationStatus
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()
        case .denied, .restricted:
            errorMessage = "Location access is disabled. Search for a city instead."
        @unknown default:
            break
        }
    }

    // MARK: - Weather Fetching

    func loadWeather(for coordinate: CLLocationCoordinate2D, cityDisplayName: String? = nil) async {
        isLoading = true
        errorMessage = nil
        activeCoordinate = coordinate

        do {
            async let currentResult = networkManager.fetchCurrentWeather(lat: coordinate.latitude, lon: coordinate.longitude)
            async let forecastResult = networkManager.fetchForecast(lat: coordinate.latitude, lon: coordinate.longitude)
            async let airResult = networkManager.fetchAirQuality(lat: coordinate.latitude, lon: coordinate.longitude)

            let (current, forecast, air) = try await (currentResult, forecastResult, airResult)

            self.currentWeather = CurrentWeatherDisplay(from: current)
            let timezoneCorrectionSeconds = -3600
            let cityTimezoneOffset = forecast.city.timezone + timezoneCorrectionSeconds
            self.timezoneOffset = cityTimezoneOffset
            let sortedForecastList = forecast.list.sorted(by: { $0.dt < $1.dt })
            let interpolatedHourly = Self.interpolateHourly(from: sortedForecastList, cityTimezoneOffset: cityTimezoneOffset, limit: 48) // fills the API's 3h gaps into true hour-by-hour cards
            self.hourly = Self.upcoming24Hours(from: interpolatedHourly) // the next 24 hours, starting at "Now", rolling past midnight if needed

            let realDaily = Array(
                Self.aggregateDaily(from: sortedForecastList, cityTimezoneOffset: cityTimezoneOffset)
                    .sorted(by: { $0.dt < $1.dt })
                    .prefix(5) // free tier only ever returns 5 real days
            )
            let extrapolatedDaily = Self.extrapolateDays(from: realDaily, count: 2, cityTimezoneOffset: cityTimezoneOffset)
            self.daily = realDaily + extrapolatedDaily // 5 real + 2 estimated = a full week

            self.airQuality = air.list.first
            self.cityName = cityDisplayName ?? current.name
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func refresh() async {
        guard let activeCoordinate else { return }
        await loadWeather(for: activeCoordinate, cityDisplayName: cityName)
    }

    
    private static func extrapolateDays(from realDays: [DailyWeather], count: Int, cityTimezoneOffset: Int) -> [DailyWeather] {
        guard let lastDay = realDays.last, realDays.count >= 2, count > 0 else { return [] }

        let dayInSeconds = 86_400
        let dampingFactor = 0.5 // trend continues, but softened so a short streak doesn't extrapolate into something absurd

        var minDeltas: [Double] = []
        var maxDeltas: [Double] = []
        for i in 1..<realDays.count {
            minDeltas.append(realDays[i].temp.min - realDays[i - 1].temp.min)
            maxDeltas.append(realDays[i].temp.max - realDays[i - 1].temp.max)
        }
        let avgMinDelta = (minDeltas.reduce(0, +) / Double(minDeltas.count)) * dampingFactor
        let avgMaxDelta = (maxDeltas.reduce(0, +) / Double(maxDeltas.count)) * dampingFactor

        var results: [DailyWeather] = []
        var projectedMin = lastDay.temp.min
        var projectedMax = lastDay.temp.max

        for step in 1...count {
            projectedMin += avgMinDelta
            projectedMax += avgMaxDelta
            // Guard against min creeping above max after repeated deltas.
            let finalMin = Swift.min(projectedMin, projectedMax)
            let finalMax = Swift.max(projectedMin, projectedMax)

            results.append(DailyWeather(
                dt: lastDay.dt + step * dayInSeconds,
                temp: DailyTempRange(min: finalMin, max: finalMax),
                weather: lastDay.weather,
                pop: lastDay.pop,
                windSpeed: lastDay.windSpeed,
                windDeg: lastDay.windDeg,
                humidity: lastDay.humidity,
                pressure: lastDay.pressure,
                cityTimezoneOffset: cityTimezoneOffset,
                isEstimated: true
            ))
        }

        return results
    }

   
    private static func upcoming24Hours(from hours: [HourlyWeather]) -> [HourlyWeather] {
        let nowEpoch = Int(Date().timeIntervalSince1970)
        let currentHourStart = nowEpoch - (nowEpoch % 3600)

        let futureHours = hours
            .filter { $0.dt >= currentHourStart }
            .sorted { $0.dt < $1.dt }

        return Array(futureHours.prefix(24))
    }

    
    private static func interpolateHourly(from entries: [ForecastEntry], cityTimezoneOffset: Int, limit: Int) -> [HourlyWeather] {
        guard entries.count > 1 else {
            return entries.map { HourlyWeather(entry: $0, cityTimezoneOffset: cityTimezoneOffset) }
        }

        let hourInSeconds = 3600
        var result: [HourlyWeather] = []

        outer: for i in 0..<(entries.count - 1) {
            let start = entries[i]
            let end = entries[i + 1]
            let gapSeconds = end.dt - start.dt
            let stepCount = max(1, gapSeconds / hourInSeconds) // normally 3 real hours per API step

            for step in 0..<stepCount {
                let fraction = Double(step) / Double(stepCount)
                let dt = start.dt + step * hourInSeconds

                let temp = start.main.temp + (end.main.temp - start.main.temp) * fraction
                let feelsLike = start.main.feelsLike + (end.main.feelsLike - start.main.feelsLike) * fraction
                let pop = start.pop + (end.pop - start.pop) * fraction
                // Nearest-neighbor for non-interpolatable fields.
                let weather = fraction < 0.5 ? start.weather : end.weather
                let rain = fraction < 0.5 ? start.rain : end.rain

                result.append(HourlyWeather(
                    dt: dt,
                    temp: temp,
                    feelsLike: feelsLike,
                    pop: pop,
                    weather: weather,
                    rain: rain,
                    cityTimezoneOffset: cityTimezoneOffset
                ))

                if result.count >= limit { break outer }
            }
        }

        // Make sure the very last real data point isn't dropped if we still have room.
        if result.count < limit, let last = entries.last, result.last?.dt != last.dt {
            result.append(HourlyWeather(entry: last, cityTimezoneOffset: cityTimezoneOffset))
        }

        return Array(result.prefix(limit))
    }

    
    private static func aggregateDaily(from entries: [ForecastEntry], cityTimezoneOffset: Int) -> [DailyWeather] {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(secondsFromGMT: cityTimezoneOffset) ?? .current

        var groups: [Date: [ForecastEntry]] = [:]
        for entry in entries {
            let date = Date(timeIntervalSince1970: TimeInterval(entry.dt))
            let dayStart = calendar.startOfDay(for: date)
            groups[dayStart, default: []].append(entry)
        }

        return groups.keys.sorted().compactMap { day in
            guard let dayEntries = groups[day], !dayEntries.isEmpty else { return nil }

            let minTemp = dayEntries.map(\.main.tempMin).min() ?? dayEntries[0].main.temp
            let maxTemp = dayEntries.map(\.main.tempMax).max() ?? dayEntries[0].main.temp
            let peakPop = dayEntries.map(\.pop).max() ?? 0

            // Pick the entry closest to noon (in the city's local time) as the representative reading.
            let representative = dayEntries.min { lhs, rhs in
                let lhsHour = calendar.component(.hour, from: Date(timeIntervalSince1970: TimeInterval(lhs.dt)))
                let rhsHour = calendar.component(.hour, from: Date(timeIntervalSince1970: TimeInterval(rhs.dt)))
                return abs(lhsHour - 12) < abs(rhsHour - 12)
            } ?? dayEntries[0]

            return DailyWeather(
                dt: Int(day.timeIntervalSince1970),
                temp: DailyTempRange(min: minTemp, max: maxTemp),
                weather: representative.weather,
                pop: peakPop,
                windSpeed: representative.wind.speed * 3.6, // m/s -> km/h
                windDeg: representative.wind.deg,
                humidity: representative.main.humidity,
                pressure: representative.main.pressure,
                cityTimezoneOffset: cityTimezoneOffset
            )
        }
    }

    // MARK: - City Search

    func onSearchQueryChanged(_ query: String) {
        searchQuery = query
        searchTask?.cancel()

        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            searchResults = []
            return
        }

        searchTask = Task { [weak self] in
            guard let self else { return }
            // Debounce
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            await self.performSearch(query: query)
        }
    }

    private func performSearch(query: String) async {
        isSearching = true
        do {
            let cities = try await networkManager.searchCities(query: query)
            guard !Task.isCancelled else { return }

            let results = cities.map { CitySearchResult(geocoding: $0) }
            searchResults = results
            isSearching = false

            // Enrich each result with a live temperature snapshot from the free
            // current-weather endpoint.
            for index in results.indices {
                let city = results[index].geocoding
                Task {
                    if let weather = try? await networkManager.fetchCurrentWeather(lat: city.lat, lon: city.lon) {
                        await MainActor.run {
                            guard let currentIndex = self.searchResults.firstIndex(where: { $0.id == results[index].id }) else { return }
                            let weatherInfo = weather.weather.first
                            
                            self.searchResults[currentIndex].temperature = weather.main.temp
                            self.searchResults[currentIndex].conditionSymbol = weatherInfo?.sfSymbolName ?? "cloud.fill"
                            
                            // 💡 1. تحديث اسم حالة الطقس هنا
                            self.searchResults[currentIndex].conditionName = weatherInfo?.description.capitalized ?? weatherInfo?.main ?? "Main"
                            
                            self.searchResults[currentIndex].isLoading = false
                        }
                    }
                }
            }
        } catch {
            searchResults = []
            isSearching = false
        }
    }
    func selectCity(_ result: CitySearchResult) {
        let coordinate = CLLocationCoordinate2D(latitude: result.geocoding.lat, longitude: result.geocoding.lon)
        isSearchPresented = false
        searchQuery = ""
        searchResults = []
        Task {
            await loadWeather(for: coordinate, cityDisplayName: result.geocoding.displayName)
        }
    }

    // MARK: - Derived / Formatted Values

    var temperatureText: String {
        guard let temp = currentWeather?.temp else { return "--°" }
        return "\(Int(temp.rounded()))°"
    }

    var conditionText: String {
        currentWeather?.weather.first?.description.capitalized ?? ""
    }

    var highLowText: String {
        guard let currentWeather else { return "" }
        return "H:\(Int(currentWeather.tempMax.rounded()))°  L:\(Int(currentWeather.tempMin.rounded()))°"
    }

    var conditionSymbol: String {
        currentWeather?.weather.first?.sfSymbolName ?? "cloud.fill"
    }

    var isDaytime: Bool {
        currentWeather?.weather.first?.isDaytime ?? true
    }
    
         func rainfallText(for item: HourlyWeatherResponse) -> String {
            if let amount = item.rain?.oneHour, amount > 0 {
                return String(format: "%.1f mm", amount)
            } else {
                return "0 mm"
            }
        }
    
}

// MARK: - CLLocationManagerDelegate

extension WeatherViewModel: CLLocationManagerDelegate {

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            let status = manager.authorizationStatus
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                manager.requestLocation()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        Task { @MainActor in
            await self.loadWeather(for: location.coordinate)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.errorMessage = "Couldn't determine your location. Try searching for a city."
        }
    }
}
