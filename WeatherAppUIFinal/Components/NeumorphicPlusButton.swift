//
//  NeumorphicPlusButton.swift
//  WeatherAppUIFinal
//
//  Created by Ghadi Almazmomi on 18/07/2026.
//

import SwiftUI

struct NeumorphicPlusButton: View {
    @State private var isPressed = false
 
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                isPressed.toggle()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    isPressed = false
                }
            }
        } label: {
            ZStack {
               // Color.black
                // Outer dark ring (depth)
                Circle()
                    .fill(Color.shadowDark)
                    .frame(width: 60, height: 60)
 
                // Mid ring
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.28, green: 0.27, blue: 0.42),
                                Color(red: 0.14, green: 0.13, blue: 0.25)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
 
                // White neumorphic surface
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.97, green: 0.97, blue: 0.99),
                                Color(red: 0.86, green: 0.86, blue: 0.90)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 55, height: 55)
                    // Light highlight (top-left)
                    .shadow(color: .white.opacity(0.2), radius: 8, x: -6, y: -6)
                    // Dark shadow (bottom-right)
                    .shadow(color: Color.shadowDark.opacity(0.7), radius: 12, x: 8, y: 8)
 
                // Plus icon
                Image(systemName: "plus")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(Color.accentPurple)
            }
            .scaleEffect(isPressed ? 0.93 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NeumorphicPlusButton()
}
