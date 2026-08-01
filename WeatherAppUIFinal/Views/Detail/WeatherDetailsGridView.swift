
import SwiftUI

private let gridColumns = [
    GridItem(.flexible(), spacing: 14),
    GridItem(.flexible(), spacing: 14)
]

struct WeatherDetailsGridView: View {
    @ObservedObject var viewModel: WeatherViewModel
    private let cardHeight: CGFloat = 188

    var body: some View {
        VStack(spacing: 14) {
            
            AirQualityCard(entry: viewModel.airQuality)
                .frame(height: 180)

            LazyVGrid(columns: gridColumns, spacing: 14) {
                
                UVIndexCard(uvi: viewModel.currentWeather?.uvi ?? 0)
                    .frame(height: cardHeight)

                SunriseSunsetCard(
                    sunrise: viewModel.currentWeather?.sunrise ?? 0,
                    sunset: viewModel.currentWeather?.sunset ?? 0
                )
                .frame(height: cardHeight)

                WindCard(
                    speed: viewModel.currentWeather?.windSpeed ?? 0,
                    degree: viewModel.currentWeather?.windDeg ?? 0
                )
                .frame(height: cardHeight)

                RainfallCard(rainfall: viewModel.currentWeather?.rainfallLastHour ?? 0)
                    .frame(height: cardHeight)

                FeelsLikeCard(feelsLike: viewModel.currentWeather?.feelsLike ?? 0)
                    .frame(height: cardHeight)

                HumidityCard(
                    humidity: viewModel.currentWeather?.humidity ?? 0,
                    dewPoint: viewModel.currentWeather?.dewPoint ?? 0
                )
                .frame(height: cardHeight)

                VisibilityCard(visibilityMeters: viewModel.currentWeather?.visibility ?? 0)
                    .frame(height: cardHeight)

                PressureCard(pressure: viewModel.currentWeather?.pressure ?? 0)
                    .frame(height: cardHeight)
                
            }
            .padding(.bottom, 90)
            
        }
    }
}

// MARK: - Shared Card Container (Upgraded to Native Glassmorphism Material)

struct DetailCardContainer<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.4))
                Text(title.uppercased())
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.4))
                    .tracking(0.5)
            }

            content()

            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(red: 0.12, green: 0.11, blue: 0.22).opacity(0.75))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.18), .white.opacity(0.02)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

// MARK: - 1. Air Quality (Full Width View Components)

struct AirQualityCard: View {
    let entry: AirQualityEntry?

    private var aqi: Int { entry?.main.aqi ?? 0 }
    private var progress: Double { Double(aqi) / 5.0 }

    var body: some View {
        DetailCardContainer(title: "Air Quality", icon: "aqi.medium") {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(aqi)")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("- \(entry?.main.riskLabel ?? "—")")
                        .font(.system(size: 34, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer()
                   
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(LinearGradient(colors: [.blue, .purple, .pink], startPoint: .leading, endPoint: .trailing))
                            .frame(height: 4)

                        Circle()
                            .fill(Color.white)
                            .frame(width: 10, height: 10)
                            .shadow(radius: 2)
                            .offset(x: max(0, min(geo.size.width * CGFloat(progress) - 5, geo.size.width - 10)))
                    }
                    .frame(maxHeight: .infinity, alignment: .center)
                }
                .frame(height: 14)
                Divider()
                Text("See more")
                    .font(.system(size: 24, design: .default))
                    .foregroundStyle(.white)
            }
        }
    }
}

// MARK: - 2. UV Index

struct UVIndexCard: View {
    let uvi: Double

    private var riskLabel: String {
        switch uvi {
        case ..<3: return "Low"
        case 3..<6: return "Moderate"
        case 6..<8: return "High"
        case 8..<11: return "Very High"
        default: return "Extreme"
        }
    }

    var body: some View {
        DetailCardContainer(title: "UV Index", icon: "sun.max.fill") {
            Text(String(format: "%.0f", uvi))
                .font(.system(size: 38, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.top, 20)

            Text(riskLabel)
                .font(.system(size: 28))
                .foregroundStyle(.white)
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.12))
                        .frame(height: 4)
                    Capsule()
                        .fill(LinearGradient(colors: [.blue, .purple, .pink], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * min(uvi / 11.0, 1.0), height: 4)
                }
                .frame(maxHeight: .infinity, alignment: .center)
            }
            .frame(height: 6)
        }
    }
}

// MARK: - 2 SunriseSunsetCard
struct SunriseSunsetCard: View {
    let sunrise: Int
    let sunset: Int

    private var progress: Double {
        let now = Date().timeIntervalSince1970
        guard sunset > sunrise else { return 0 }
        let value = (now - Double(sunrise)) / Double(sunset - sunrise)
        return min(max(value, 0), 1)
    }

    var body: some View {
        DetailCardContainer(title: "SUNRISE", icon: "sunrise.fill") {
            VStack(alignment: .leading, spacing: 10) {
                // وقت الشروق الأساسي
                Text(timeString(sunrise))
                    .font(.system(size: 34, weight: .regular, design: .rounded))
                    .foregroundStyle(.white)

                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let midY = h * 0.5

                    ZStack {
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: midY))
                            path.addLine(to: CGPoint(x: w, y: midY))
                        }
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)

                        SmoothSunWaveShape()
                            .stroke(
                                Color.sunSet, // اللون الداكن
                                style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                            )

                       SmoothSunWaveShape()
                            .stroke(
                                Color.sunRise,style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round)
                            )
                           
                            .mask(
                                Rectangle()
                                    .size(width: w, height: midY)
                            )

                        let point = SmoothSunWaveShape.point(at: CGFloat(progress), width: w, height: h)
               
                        Circle()
                            .fill(Color.white)
                            .frame(width: 10, height: 10)
                            .shadow(color: .white.opacity(0.8), radius: 6)
                            .position(x: point.x, y: point.y)
                    }
                }
                .frame(height: 50)

                Text("Sunset: \(timeString(sunset))")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    
            }
        }
    }

    private func timeString(_ timestamp: Int) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
}
struct SunArcShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height),
            control: CGPoint(x: rect.width / 2, y: -rect.height * 0.3)
        )
        return path
    }

    static func point(at t: Double, width: CGFloat, height: CGFloat) -> CGPoint {
        let p0 = CGPoint(x: 0, y: height)
        let control = CGPoint(x: width / 2, y: -height * 0.3)
        let p2 = CGPoint(x: width, y: height)

        let clampedT = CGFloat(min(max(t, 0), 1))
        let x = pow(1 - clampedT, 2) * p0.x + 2 * (1 - clampedT) * clampedT * control.x + pow(clampedT, 2) * p2.x
        let y = pow(1 - clampedT, 2) * p0.y + 2 * (1 - clampedT) * clampedT * control.y + pow(clampedT, 2) * p2.y
        return CGPoint(x: x, y: y)
    }
}


// MARK: - Wind Card View
struct WindCard: View {
    let speed: Double
        let degree: Int

        var body: some View {
            DetailCardContainer(title: "WIND", icon: "wind") {
                VStack {
                    Spacer()
                    
                    ZStack {
                        CompassDialView()
                            .frame(width: 118, height: 118)

                        ForEach(["N", "E", "S", "W"], id: \.self) { label in
                            compassLabel(label)
                        }

                        WindArrowShape()
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                            .frame(width: 118, height: 118)
                            .rotationEffect(.degrees(Double(degree)))

                        // MARK: 4. النص في منتصف البوصلة
                        VStack(spacing: 2) {
                            Text(String(format: "%.1f", speed))
                                .font(.system(size: 24, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                            
                            Text("km/h")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    Spacer()
                }
            }
        }

        private func compassLabel(_ label: String) -> some View {
            let angle: Double = label == "N" ? 0 : (label == "E" ? 90 : (label == "S" ? 180 : 270))
            let radius: CGFloat = 43

            return Text(label)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .offset(
                    x: radius * sin(angle * .pi / 180),
                    y: -radius * cos(angle * .pi / 180)
                )
        }
    }
// MARK: - 💡 الـ Struct المفقود (CompassDialView)
struct CompassDialView: View {
    let totalTicks = 120

        var body: some View {
            GeometryReader { geo in
                let radius = min(geo.size.width, geo.size.height) / 2
                
                ZStack {
                    ForEach(0..<totalTicks, id: \.self) { i in
                        let angle = Double(i) * (360.0 / Double(totalTicks))
                        let isMajor = i % 30 == 0
                        
                        Rectangle()
                            .fill(Color.white.opacity(isMajor ? 0.6 : 0.25))
                            .frame(width: 1, height: isMajor ? 7 : 4)
                            .offset(y: -radius + 4)
                            .rotationEffect(.degrees(angle))
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }

// MARK: - Wind Arrow Shape
struct WindArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let center = CGPoint(x: w / 2, y: h / 2)
        let outerRadius = w / 2 - 2
        let innerRadius: CGFloat = 28

        // رأس السهم
        let topY = center.y - outerRadius
        path.move(to: CGPoint(x: center.x - 5, y: topY + 7))
        path.addLine(to: CGPoint(x: center.x, y: topY))
        path.addLine(to: CGPoint(x: center.x + 5, y: topY + 7))
        
        path.move(to: CGPoint(x: center.x, y: center.y - innerRadius))
        path.addLine(to: CGPoint(x: center.x, y: topY))

        // ذيل السهم والدائرة
        let bottomY = center.y + outerRadius
        let circleRadius: CGFloat = 3.5
        
        path.move(to: CGPoint(x: center.x, y: center.y + innerRadius))
        path.addLine(to: CGPoint(x: center.x, y: bottomY - (circleRadius * 2)))
        
        path.addEllipse(in: CGRect(
            x: center.x - circleRadius,
            y: bottomY - (circleRadius * 2),
            width: circleRadius * 2,
            height: circleRadius * 2
        ))

        return path
    }
}
// MARK: - 5. Rainfall

struct RainfallCard: View {
    let rainfall: Double

   
    private var formattedRainfall: String {
        return String(format: "%.1f mm", rainfall)
    }

    private var rainfallDescription: String {
        if rainfall == 0 {
            return "0 mm expected in next 24h."
        } else if rainfall < 2.5 {
            return "Light rain expected."
        } else if rainfall < 7.6 {
            return "Moderate rain expected."
        } else {
            return "Heavy rain expected."
        }
    }

    var body: some View {
        DetailCardContainer(title: "RAINFALL", icon: "drop.fill") {
            VStack(alignment: .leading, spacing: 0) {
                Text(formattedRainfall)
                    .font(.system(size: 34, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)

                Text("in last hour")
                    .font(.system(size: 25, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))

                Spacer()

                Text(rainfallDescription)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(2)
                
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
// MARK: - 6. Feels Like

struct FeelsLikeCard: View {
    let feelsLike: Double

    var body: some View {
        DetailCardContainer(title: "Feels Like", icon: "thermometer.medium") {
            VStack(alignment: .leading) {
                Text("\(Int(feelsLike.rounded()))°")
                    .font(.system(size: 38, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)

                Spacer()
                
                Text("Similar to actual temp.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(2)
            }
        }
    }
}

// MARK: - 7. Humidity

struct HumidityCard: View {
    let humidity: Int
    let dewPoint: Double

    var body: some View {
        DetailCardContainer(title: "Humidity", icon: "humidity.fill") {
            VStack(alignment: .leading) {
                Text("\(humidity)%")
                    .font(.system(size: 38, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                
                Spacer()
                
                Text("The dew point is \(Int(dewPoint.rounded()))°")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(2)
            }
        }
    }
}

// MARK: - 8. Visibility

struct VisibilityCard: View {
    let visibilityMeters: Int

    private var kilometers: Double { Double(visibilityMeters) / 1000.0 }

    var body: some View {
        DetailCardContainer(title: "Visibility", icon: "eye.fill") {
            VStack(alignment: .leading, spacing: 0) {
                Text(String(format: "%.0f km", kilometers))
                    .font(.system(size: 38, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)

                Spacer()
                
                Text("Perfect clear view")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
            }
           
        }
    }
}

// MARK: - 9. Pressure (Circular Gauge, Full Width View Components)
private enum PressureGaugeMetrics {
    static let minPressure: Double = 960
    static let maxPressure: Double = 1040
    /// The gauge never draws fully closed/open so the indicator stays visible.
    static let progressRange: ClosedRange<Double> = 0.05...0.95

    static let size: CGFloat = 130
    static let ringDiameter: CGFloat = 116

    static let tickCount = 60
    static let tickWidth: CGFloat = 1.8
    static let tickLength: CGFloat = 9

    static let indicatorSize = CGSize(width: 4, height: 14)
    static let tailLength: Double = 0.18
    /// Small overshoot so the glow tail visually touches the indicator.
    static let tailTrimBuffer: Double = 0.07
    static let glowLineWidth: CGFloat = 8

    /// How far the ticks/indicator sit inward from the circle's edge.
    static let edgeInset: CGFloat = 7
}

// MARK: - Helpers

private extension Double {
    /// Converts a 0...1 progress value into the angle (degrees) used to
    /// rotate elements around the gauge, with 0 pointing to 12 o'clock.
    var gaugeAngleDegrees: Double { self * 360 - 90 }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

// MARK: - PressureCard

struct PressureCard: View {
    /// Pressure value in hPa (e.g. 1013).
    let pressure: Int

    private var progress: Double {
        let normalized = (Double(pressure) - PressureGaugeMetrics.minPressure)
            / (PressureGaugeMetrics.maxPressure - PressureGaugeMetrics.minPressure)
        return normalized.clamped(to: PressureGaugeMetrics.progressRange)
    }

    var body: some View {
        DetailCardContainer(title: "PRESSURE", icon: "gauge.with.dots.needle.bottom.50percent") {
            ZStack {
                // 1. Background ticks
                GaugeTicksView(tickCount: PressureGaugeMetrics.tickCount)
                    .foregroundStyle(Color.white.opacity(0.18))

                // 2. Glow tail leading up to the current value
                GaugeGlowTail(progress: progress)
                    .frame(width: PressureGaugeMetrics.ringDiameter,
                           height: PressureGaugeMetrics.ringDiameter)

                // 3. Indicator capsule marking the exact value
                GaugeIndicator(progress: progress)
            }
            .frame(width: PressureGaugeMetrics.size, height: PressureGaugeMetrics.size)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }
}

// MARK: - Reusable gauge pieces
struct GaugeTicksView: View {
    let tickCount: Int

    var body: some View {
        GeometryReader { geo in
            let radius = min(geo.size.width, geo.size.height) / 2
            ZStack {
                ForEach(0..<tickCount, id: \.self) { index in
                    Rectangle()
                        .frame(width: PressureGaugeMetrics.tickWidth,
                               height: PressureGaugeMetrics.tickLength)
                        .offset(y: -radius + PressureGaugeMetrics.edgeInset)
                        .rotationEffect(.degrees(Double(index) * (360.0 / Double(tickCount))))
                }
            }
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }
}

private struct GaugeGlowTail: View {
    let progress: Double

    var body: some View {
        Circle()
            .trim(
                from: max(0, progress - PressureGaugeMetrics.tailLength),
                to: progress + PressureGaugeMetrics.tailTrimBuffer
            )
            .stroke(
                AngularGradient(
                    colors: [
                        Color.white.opacity(0.95),
                        Color.white.opacity(0.2),
                        Color.white.opacity(0.0)
                    ],
                    center: .center,
                    startAngle: .degrees((progress + 70)),
                    endAngle: .degrees(progress.gaugeAngleDegrees)
                ),
                style: StrokeStyle(lineWidth: PressureGaugeMetrics.glowLineWidth, lineCap: .butt)
            )
            .rotationEffect(.degrees(-180))
    }
}

private struct GaugeIndicator: View {
    let progress: Double

    var body: some View {
        GeometryReader { geo in
            let radius = min(geo.size.width, geo.size.height) / 2
            Capsule()
                .fill(Color.white)
                .shadow(color: .white.opacity(0.9), radius: 4)
                .frame(width: PressureGaugeMetrics.indicatorSize.width,
                       height: PressureGaugeMetrics.indicatorSize.height)
                .offset(y: -radius + PressureGaugeMetrics.edgeInset)
                .rotationEffect(.degrees(progress.gaugeAngleDegrees), anchor: .center)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }
}

#Preview {
    ZStack {
       LinearGradient(colors: [Color(red: 0.15, green: 0.15, blue: 0.3), Color(red: 0.08, green: 0.08, blue: 0.15)], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        
        ScrollView {
            WeatherDetailsGridView(viewModel: WeatherViewModel())
                .preferredColorScheme(.dark)
                .padding(16)
                
        }
    }
}

