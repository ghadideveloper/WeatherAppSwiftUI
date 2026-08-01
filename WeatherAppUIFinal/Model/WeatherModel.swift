//
//  WeatherModel.swift
//  WeatherApp
//
//  Codable models mapping OpenWeather's FREE-TIER endpoints:
//    - Current Weather Data API 2.5  (/data/2.5/weather)
//    - 5 Day / 3 Hour Forecast API 2.5 (/data/2.5/forecast)
//    - Air Pollution API             (/data/2.5/air_pollution)
//    - Geocoding API                 (/geo/1.0/direct, /geo/1.0/reverse)
//
//  None of these require the paid "One Call by Call" subscription — they
//  work with any standard free OpenWeather API key.
//

import Foundation

// MARK: - Shared Sub-structures

struct Coord: Codable {
    let lon: Double
    let lat: Double
}

struct MainWeatherInfo: Codable {
    let temp: Double
    let feelsLike: Double
    let pressure: Int
    let humidity: Int
    let tempMin: Double
    let tempMax: Double

    enum CodingKeys: String, CodingKey {
        case temp, pressure, humidity
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
    }
}

struct WindInfo: Codable {
    let speed: Double
    let deg: Int
    let gust: Double?
}

struct CloudsInfo: Codable {
    let all: Int
}

struct SysInfo: Codable {
    let sunrise: Int
    let sunset: Int
}

struct Precipitation: Codable {
    let oneHour: Double?
    let threeHour: Double?

    enum CodingKeys: String, CodingKey {
        case oneHour = "1h"
        case threeHour = "3h"
    }
}

// MARK: - Shared Weather Condition

struct WeatherCondition: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String

    var sfSymbolName: String {
        switch icon.dropLast() {
        case "01": return "sun.max.fill"
        case "02": return "cloud.sun.fill"
        case "03": return "cloud.fill"
        case "04": return "smoke.fill"
        case "09": return "cloud.drizzle.fill"
        case "10": return "cloud.rain.fill"
        case "11": return "cloud.bolt.fill"
        case "13": return "cloud.snow.fill"
        case "50": return "cloud.fog.fill"
        default: return "cloud.fill"
        }
    }

    var isDaytime: Bool {
        icon.hasSuffix("d")
    }
}

// MARK: - Current Weather (/data/2.5/weather)

struct CurrentWeatherResponse: Codable {
    let coord: Coord
    let weather: [WeatherCondition]
    let main: MainWeatherInfo
    let visibility: Int?
    let wind: WindInfo
    let rain: Precipitation?
    let snow: Precipitation?
    let clouds: CloudsInfo
    let dt: Int
    let sys: SysInfo
    let timezone: Int
    let name: String
}

// MARK: - 5 Day / 3 Hour Forecast (/data/2.5/forecast)

struct ForecastResponse: Codable {
    let list: [ForecastEntry]
    let city: ForecastCity
}

struct ForecastEntry: Codable, Identifiable {
    var id: Int { dt }
    let dt: Int
    let main: MainWeatherInfo
    let weather: [WeatherCondition]
    let clouds: CloudsInfo
    let wind: WindInfo
    let visibility: Int?
    let pop: Double
    let rain: Precipitation?
    let snow: Precipitation?
    let dtTxt: String

    enum CodingKeys: String, CodingKey {
        case dt, main, weather, clouds, wind, visibility, pop, rain, snow
        case dtTxt = "dt_txt"
    }
}

struct ForecastCity: Codable {
    let name: String
    let country: String
    let sunrise: Int
    let sunset: Int
    let timezone: Int
}

// MARK: - Derived Display Models
struct CurrentWeatherDisplay {
    let temp: Double
    let tempMin: Double
    let tempMax: Double
    let feelsLike: Double
    let pressure: Int
    let humidity: Int
    let dewPoint: Double
    let windSpeed: Double
    let windDeg: Int
    let visibility: Int
    let sunrise: Int
    let sunset: Int
    let rainfallLastHour: Double
    let weather: [WeatherCondition]
    let uvi: Double

    init(from response: CurrentWeatherResponse) {
        temp = response.main.temp
        tempMin = response.main.tempMin
        tempMax = response.main.tempMax
        feelsLike = response.main.feelsLike
        pressure = response.main.pressure
        humidity = response.main.humidity
        dewPoint = CurrentWeatherDisplay.calculateDewPoint(temperature: response.main.temp, humidity: response.main.humidity)
        windSpeed = response.wind.speed * 3.6 // m/s -> km/h
        windDeg = response.wind.deg
        visibility = response.visibility ?? 10_000
        sunrise = response.sys.sunrise
        sunset = response.sys.sunset
        rainfallLastHour = response.rain?.oneHour ?? 0
        weather = response.weather
        uvi = 0
    }

    /// Magnus formula dew point approximation (°C in, °C out).
    private static func calculateDewPoint(temperature: Double, humidity: Int) -> Double {
        let a = 17.27
        let b = 237.7
        let relativeHumidity = max(Double(humidity), 1) / 100.0
        let alpha = ((a * temperature) / (b + temperature)) + log(relativeHumidity)
        return (b * alpha) / (a - alpha)
    }
}

struct HourlyWeather: Identifiable {
    var id: Int { dt }
    let dt: Int
    let temp: Double
    let feelsLike: Double
    let pop: Double
    let weather: [WeatherCondition]
    let rain: Precipitation?
   let cityTimezoneOffset: Int

    init(entry: ForecastEntry, cityTimezoneOffset: Int = 0) {
        dt = entry.dt
        temp = entry.main.temp
        feelsLike = entry.main.feelsLike
        pop = entry.pop
        weather = entry.weather
        rain = entry.rain
        self.cityTimezoneOffset = cityTimezoneOffset
    }

    init(dt: Int, temp: Double, feelsLike: Double, pop: Double, weather: [WeatherCondition], rain: Precipitation?, cityTimezoneOffset: Int = 0) {
        self.dt = dt
        self.temp = temp
        self.feelsLike = feelsLike
        self.pop = pop
        self.weather = weather
        self.rain = rain
        self.cityTimezoneOffset = cityTimezoneOffset
    }

    private var cityCalendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(secondsFromGMT: cityTimezoneOffset) ?? .current
        return calendar
    }

    var dayDate: Bool {
        let date = Date(timeIntervalSince1970: TimeInterval(dt))
        return cityCalendar.isDateInToday(date)
    }

    var hourLabel: String {
        let date = Date(timeIntervalSince1970: TimeInterval(dt))
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        formatter.timeZone = cityCalendar.timeZone
        return formatter.string(from: date)
    }

    var precipitationPercent: Int {
        Int((pop * 100).rounded())
    }
}

struct DailyWeather: Identifiable {
    var id: Int { dt }
    let dt: Int
    let temp: DailyTempRange
    let weather: [WeatherCondition]
    let pop: Double
    let windSpeed: Double
    let windDeg: Int
    let humidity: Int
    let pressure: Int
    let cityTimezoneOffset: Int
    let isEstimated: Bool

    init(dt: Int, temp: DailyTempRange, weather: [WeatherCondition], pop: Double, windSpeed: Double, windDeg: Int, humidity: Int, pressure: Int, cityTimezoneOffset: Int = 0, isEstimated: Bool = false) {
        self.dt = dt
        self.temp = temp
        self.weather = weather
        self.pop = pop
        self.windSpeed = windSpeed
        self.windDeg = windDeg
        self.humidity = humidity
        self.pressure = pressure
        self.cityTimezoneOffset = cityTimezoneOffset
        self.isEstimated = isEstimated
    }

    private var cityCalendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(secondsFromGMT: cityTimezoneOffset) ?? .current
        return calendar
    }

    var dayLabel: String {
        let date = Date(timeIntervalSince1970: TimeInterval(dt))
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        formatter.timeZone = cityCalendar.timeZone
        return formatter.string(from: date)
    }

    var dayDate: Bool {
        let date = Date(timeIntervalSince1970: TimeInterval(dt))
        return cityCalendar.isDateInToday(date)
    }

    var precipitationPercent: Int {
        Int((pop * 100).rounded())
    }
}

struct DailyTempRange {
    let min: Double
    let max: Double
}

// MARK: - Air Quality (Air Pollution API)

struct AirQualityResponse: Codable {
    let list: [AirQualityEntry]
}

struct AirQualityEntry: Codable {
    let main: AirQualityIndex
    let components: AirQualityComponents
}

struct AirQualityIndex: Codable {
    /// 1 = Good, 2 = Fair, 3 = Moderate, 4 = Poor, 5 = Very Poor
    let aqi: Int

    var riskLabel: String {
        switch aqi {
        case 1: return "Good"
        case 2: return "Fair"
        case 3: return "Low Health Risk"
        case 4: return "High Health Risk"
        case 5: return "Very High Risk"
        default: return "Unknown"
        }
    }
}

struct AirQualityComponents: Codable {
    let co: Double
    let no2: Double
    let o3: Double
    let pm2_5: Double
    let pm10: Double
    let so2: Double
}

// MARK: - Geocoding (City Search)

struct GeocodingResult: Codable, Identifiable, Sendable {
    var id: String { "\(name)-\(lat)-\(lon)" }
    let name: String
    let lat: Double
    let lon: Double
    let country: String
    let state: String?

    var displayName: String {
        if let state, !state.isEmpty {
            return "\(name), \(state)"
        }
        return "\(name), \(country)"
    }
}

struct CitySearchResult: Identifiable, Sendable {
    let id = UUID()
    let geocoding: GeocodingResult
    var temperature: Double?
    var conditionSymbol: String = "cloud.fill"
    var conditionName: String = "--"
    var isLoading: Bool = true

    var localizedConditionName: String {
        if conditionName.isEmpty || conditionName == "--" {
            return "Unknown"
        }
        return conditionName
    }
    
    
}
import Foundation

// MARK: - 1. الاستجابة الرئيسية للساعة
struct HourlyWeatherResponse: Codable {
    let dt: Int
    let main: MainWeatherData
    let rain: RainVolume?
    enum CodingKeys: String, CodingKey {
        case dt
        case main
        case rain
    }
}

// MARK:  (MainWeatherData)
struct MainWeatherData: Codable {
    let temp: Double
    let feelsLike: Double?
    let tempMin: Double?
    let tempMax: Double?
    let pressure: Int?
    let humidity: Int?

    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case pressure
        case humidity
    }
}

// MARK: (RainVolume)
struct RainVolume: Codable {
    let oneHour: Double?
    let threeHours: Double?

    enum CodingKeys: String, CodingKey {
        case oneHour = "1h"
        case threeHours = "3h"
    }
}
