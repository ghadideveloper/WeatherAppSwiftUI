

import SwiftUI
import BottomSheet



struct WeatherBottomSheetView: View {
    @ObservedObject var viewModel: WeatherViewModel
        var bottomSheetTranslationProrated: CGFloat = 1
        @Binding var selectedDetent: BottomSheet.PresentationDetent

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                segmentedPicker
                
                Group {
                    switch viewModel.selectedSegment {
                    case .hourly:
                        hourlyForecastRow
                    case .weekly:
                        weeklyForecastList
                    }
                }
                
                WeatherDetailsGridView(viewModel: viewModel)
                    .padding(.bottom, 40)
            }
            .padding(.horizontal, 20)
            .padding(.top, 0)
        }
        .scrollDisabled(bottomSheetTranslationProrated < 0.8)
        .backgroundBlur(radius: 25, opaque: true)
        .background(Color.bottomSheetBackground)
        .clipShape(RoundedRectangle(cornerRadius: 44))
        .innerShadow(
            shape: RoundedRectangle(cornerRadius: 44),
            color: Color.bottomSheetBorderMiddle,
            lineWidth: 1,
            offsetX: 0,
            offsetY: 1,
            blur: 0,
            blendMode: .overlay,
            opacity: 1 - bottomSheetTranslationProrated
        )
        
        .overlay {
            // MARK: Drag Indicator
            RoundedRectangle(cornerRadius: 10)
                .fill(.black.opacity(0.3))
                .frame(width: 48, height: 5)
                .frame(height: 20)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, 8)
        }
    }

    // MARK: - Custom Capsule Segmented Picker

    private var segmentedPicker: some View {
        VStack(spacing: 5) {
            // MARK: Segmented Buttons
            HStack {
                ForEach(ForecastSegment.allCases, id: \.self) { segment in
                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            viewModel.selectedSegment = segment
                        }
                    } label: {
                        Text(segment.rawValue)
                            .frame(minWidth: 0, maxWidth: .infinity)
                    }
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.secondary)
            
            // MARK: Separator
            Divider()
                .background(.white.opacity(0.5))
                .blendMode(.overlay)
                .shadow(color: .black.opacity(0.8), radius: 0, x: 0, y: 1)
                .blendMode(.overlay)
                .overlay {
                    // MARK: Underline
                    HStack {
                        Divider()
                            .containerRelativeFrame(.horizontal) { length, axis in
                                length / 2
                            }
                            .frame(height: 3)
                            .background(Color.underline)
                            .blendMode(.overlay)
                    }
                    .frame(maxWidth: .infinity, alignment: ForecastSegment.hourly == viewModel.selectedSegment ? .leading : .trailing)
                    .offset(y: -1)
                }
        }
        .padding(.top, 10)
    }

    // MARK: - Hourly Forecast

    private var hourlyForecastRow: some View {
      
        let cityTimezoneOffset = viewModel.timezoneOffset

      
        let upcomingHours = viewModel.hourly.sorted(by: { $0.dt < $1.dt })

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(upcomingHours.enumerated()), id: \.element.dt) { index, hour in
                    HourlyPillCard(
                        hour: hour,
                        isCurrentHour: index == 0,
                        timeZoneOffset: cityTimezoneOffset
                    )
                }
                .transition(.offset(x: -430))
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Weekly Forecast

    private var weeklyForecastList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(viewModel.daily.sorted(by: { $0.dt < $1.dt }), id: \.dt) { day in
                    WeeklyRowCard(day: day)
                }
                .transition(.offset(x: 430))
            }
        }
    }
}

// MARK: - Hourly Pill Card

struct HourlyPillCard: View {
    let hour: HourlyWeather
    var isCurrentHour: Bool = false

    var timeZoneOffset: Int = 0

    var body: some View {
        ZStack {
            // MARK: Card
            RoundedRectangle(cornerRadius: 30)
                .fill(Color.forecastCardBackground.opacity(isCurrentHour ? 1 : 0.2))
                .frame(width: 60, height: 146)
                .shadow(
                    color: .black.opacity(isCurrentHour ? 0.4 : 0.25),
                    radius: isCurrentHour ? 14 : 10,
                    x: 5,
                    y: 4
                )
                .overlay {
                    // MARK: Card Border
                    RoundedRectangle(cornerRadius: 30)
                        .strokeBorder(.white.opacity(isCurrentHour ? 0.5 : 0.2))
                        .blendMode(.overlay)
                }
                .innerShadow(shape: RoundedRectangle(cornerRadius: 30), color: .white.opacity(0.25), lineWidth: 1, offsetX: 1, offsetY: 1, blur: 0, blendMode: .overlay)
            
            // MARK: Content
            VStack(spacing: 16) {
                Text(isCurrentHour ? "Now" : hour.hourLabel)
                    
                    .font(.subheadline.weight(.semibold))
                
                VStack(spacing: -4) {
                    Image(systemName: hour.weather.first?.sfSymbolName ?? "cloud.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                    
                    Text("\(hour.precipitationPercent)%")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(Color.probabilityText)
                        .opacity(hour.precipitationPercent > 0 ? 1 : 0)
                }
                .frame(height: 42)
                
                Text("\(Int(hour.temp.rounded()))°")
                    .font(.title3)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 16)
            .frame(width: 60, height: 146)
        }
    }
}

// MARK: - Weekly Row Card

struct WeeklyRowCard: View {
    let day: DailyWeather

    var body: some View {
        let isToday = day.dayDate

        ZStack {
            // MARK: Card
            RoundedRectangle(cornerRadius: 30)
                .fill(Color.forecastCardBackground1.opacity(isToday ? 1.0 : 0.2))
                .frame(width: 60, height: 146)
                .shadow(color: .black.opacity(0.25), radius: 10, x: 5, y: 4)
                .overlay {
                    // MARK: Card Border
                    RoundedRectangle(cornerRadius: 30)
                        .strokeBorder(.white.opacity(isToday ? 0.5 : 0.2))
                        .blendMode(.overlay)
                }
                .innerShadow(shape: RoundedRectangle(cornerRadius: 30), color: .white.opacity(0.25), lineWidth: 1, offsetX: 1, offsetY: 1, blur: 0, blendMode: .overlay)
            
            
            // MARK: Content
            VStack(spacing: 16) {
                Text(isToday ? "Today" : day.dayLabel)
                    .font(.subheadline.weight(.semibold))
                
                VStack(spacing: -4) {
                    Image(systemName: day.weather.first?.sfSymbolName ?? "cloud.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                    
                    Text("\(day.precipitationPercent)%")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(Color.probabilityText)
                        .opacity(day.precipitationPercent > 0 ? 1 : 0)
                }
                .frame(height: 42)
                
                Text("\(Int(day.temp.max.rounded()))°")
                    .font(.title3)

               
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 16)
            .frame(width: 60, height: 146)
        }
    }
}

#Preview {
    ZStack {
        WeatherBottomSheetView(viewModel: WeatherViewModel(), selectedDetent: .constant(.medium))
            .preferredColorScheme(.dark)
            .background(Color.background)
    }
}
