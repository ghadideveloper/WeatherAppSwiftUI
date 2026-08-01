//
//  Extensions.swift
//  WeatherAppUIFinal
//
//  Created by Ghadi Almazmomi on 18/07/2026.
//
import SwiftUI

extension Color {
    static let background = LinearGradient(gradient: Gradient(colors: [Color("Background 1"), Color("Background 2")]), startPoint: .topLeading, endPoint: .bottomTrailing)
    static let bottomSheetBackground = LinearGradient(gradient: Gradient(colors: [Color("Background 1").opacity(0.26), Color("Background 2").opacity(0.26)]), startPoint: .topLeading, endPoint: .bottomTrailing)
    static let navBarBackground = LinearGradient(gradient: Gradient(colors: [Color("Background 1").opacity(0.1), Color("Background 2").opacity(0.1)]), startPoint: .topLeading, endPoint: .bottomTrailing)
    static let tabBarBackground = LinearGradient(gradient: Gradient(colors: [Color("Tab Bar Background 1").opacity(0.26), Color("Tab Bar Background 2").opacity(0.26)]), startPoint: .top, endPoint: .bottom)
    static let weatherWidgetBackground = LinearGradient(gradient: Gradient(colors: [Color("Weather Widget Background 1"), Color("Weather Widget Background 2")]), startPoint: .leading, endPoint: .trailing)
    static let bottomSheetBorderMiddle = LinearGradient(gradient: Gradient(stops: [.init(color: .white, location: 0), .init(color: .clear, location: 0.2)]), startPoint: .top, endPoint: .bottom)
    static let bottomSheetBorderTop = LinearGradient(gradient: Gradient(colors: [.white.opacity(0), .white.opacity(0.5), .white.opacity(0)]), startPoint: .leading, endPoint: .trailing)
    static let underline = LinearGradient(gradient: Gradient(colors: [.white.opacity(0), .white, .white.opacity(0)]), startPoint: .leading, endPoint: .trailing)
    static let tabBarBorder1 = Color("Tab Bar Border").opacity(0.5)
    static let forecastCardBackground1 = Color("Forecast Card Background")
    static let probabilityText1 = Color("Probability Text")
    static let deepNavy      = Color(red: 0.13, green: 0.13, blue: 0.22)
       static let midNavy       = Color(red: 0.18, green: 0.17, blue: 0.30)
       static let archPurple    = Color(red: 0.22, green: 0.20, blue: 0.38)
       static let accentPurple  = Color(red: 0.27, green: 0.22, blue: 0.72)
       static let glowPurple    = Color(red: 0.40, green: 0.35, blue: 0.85)
       static let lightGray     = Color(red: 0.93, green: 0.93, blue: 0.95)
       static let shadowDark    = Color(red: 0.08, green: 0.08, blue: 0.16)
    static let bar = RadialGradient(gradient: Gradient(colors: [Color("bar 2"), Color("bar 1").opacity(0.8), Color("bar 1")]),
                                                    center: UnitPoint(x: 0.35, y: 0.35),
                                                    startRadius: 5,
                                                    endRadius: 100
                                                )
    
    static let airQuality = LinearGradient(gradient: Gradient(colors: [Color("Air one"), Color("Air two")]), startPoint: .leading, endPoint: .trailing)
    
    static let backgroundMain = LinearGradient(gradient: Gradient(colors: [Color("background main two"), Color("background main one")]), startPoint: .topLeading, endPoint: .bottomTrailing)
}

extension View {
    func backgroundBlur(radius: CGFloat = 3, opaque: Bool = false) -> some View {
        self
            .background(
              Blur(radius: radius, opaque: opaque)
            )
    }
}

extension View {
    func innerShadow<S: Shape, SS: ShapeStyle>(shape: S, color: SS, lineWidth: CGFloat = 1, offsetX: CGFloat = 0, offsetY: CGFloat = 0, blur: CGFloat = 4, blendMode: BlendMode = .normal, opacity: Double = 1) -> some View {
        return self
            .overlay {
                shape
                    .stroke(color, lineWidth: lineWidth)
                    .blendMode(blendMode)
                    .offset(x: offsetX, y: offsetY)
                    .blur(radius: blur)
                    .mask(shape)
                    .opacity(opacity)
            }
    }
}




