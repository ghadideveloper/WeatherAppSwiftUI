//
//  Shapes.swift
//  WeatherAppUIFinal
//
//  Created by Ghadi Almazmomi on 18/07/2026.
//

import SwiftUI



struct Trapezoid: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.size.width
        let height = rect.size.height
        path.move(to: CGPoint(x: 0, y: 0.37933*height))
        path.addCurve(to: CGPoint(x: 0.03312*width, y: 0.02962*height), control1: CGPoint(x: 0, y: 0.18051*height), control2: CGPoint(x: 0, y: 0.0811*height))
        path.addCurve(to: CGPoint(x: 0.21492*width, y: 0.04527*height), control1: CGPoint(x: 0.06623*width, y: -0.02185*height), control2: CGPoint(x: 0.1158*width, y: 0.00052*height))
        path.addLine(to: CGPoint(x: 0.9003*width, y: 0.35467*height))
        path.addCurve(to: CGPoint(x: 0.98602*width, y: 0.42141*height), control1: CGPoint(x: 0.94813*width, y: 0.37626*height), control2: CGPoint(x: 0.97204*width, y: 0.38705*height))
        path.addCurve(to: CGPoint(x: width, y: 0.59965*height), control1: CGPoint(x: width, y: 0.45576*height), control2: CGPoint(x: width, y: 0.50373*height))
        path.addLine(to: CGPoint(x: width, y: 0.74825*height))
        path.addCurve(to: CGPoint(x: 0.98116*width, y: 0.96286*height), control1: CGPoint(x: width, y: 0.86677*height), control2: CGPoint(x: width, y: 0.92603*height))
        path.addCurve(to: CGPoint(x: 0.87135*width, y: 0.99967*height), control1: CGPoint(x: 0.96232*width, y: 0.99967*height), control2: CGPoint(x: 0.93199*width, y: 0.99967*height))
        path.addLine(to: CGPoint(x: 0.12865*width, y: 0.99967*height))
        path.addCurve(to: CGPoint(x: 0.01884*width, y: 0.96286*height), control1: CGPoint(x: 0.06801*width, y: 0.99967*height), control2: CGPoint(x: 0.03768*width, y: 0.99967*height))
        path.addCurve(to: CGPoint(x: 0, y: 0.74825*height), control1: CGPoint(x: 0, y: 0.92603*height), control2: CGPoint(x: 0, y: 0.86677*height))
        path.addLine(to: CGPoint(x: 0, y: 0.37933*height))
        path.closeSubpath()
        return path
    }
}


struct MyIcon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.size.width
        let height = rect.size.height
        path.move(to: CGPoint(x: 0.42105*width, y: 0))
        path.addLine(to: CGPoint(x: 0.57895*width, y: 0))
        path.addCurve(to: CGPoint(x: 0.77343*width, y: 0.48699*height), control1: CGPoint(x: 0.69925*width, y: 0), control2: CGPoint(x: 0.73497*width, y: 0.2414*height))
        path.addCurve(to: CGPoint(x: 0.98496*width, y: height), control1: CGPoint(x: 0.81325*width, y: 0.74125*height), control2: CGPoint(x: 0.85338*width, y: height))
        path.addLine(to: CGPoint(x: 0.01504*width, y: height))
        path.addCurve(to: CGPoint(x: 0.22657*width, y: 0.48699*height), control1: CGPoint(x: 0.14662*width, y: height), control2: CGPoint(x: 0.18675*width, y: 0.74125*height))
        path.addCurve(to: CGPoint(x: 0.42105*width, y: 0), control1: CGPoint(x: 0.26503*width, y: 0.2414*height), control2: CGPoint(x: 0.30075*width, y: 0))
        path.closeSubpath()
        var strokePath3 = Path()
        strokePath3.move(to: CGPoint(x: 0.42105*width, y: 0.0025*height))
        strokePath3.addLine(to: CGPoint(x: 0.57895*width, y: 0.0025*height))
        strokePath3.addCurve(to: CGPoint(x: 0.70616*width, y: 0.15301*height), control1: CGPoint(x: 0.63881*width, y: 0.0025*height), control2: CGPoint(x: 0.67755*width, y: 0.0625*height))
        strokePath3.addCurve(to: CGPoint(x: 0.77256*width, y: 0.48795*height), control1: CGPoint(x: 0.73482*width, y: 0.2437*height), control2: CGPoint(x: 0.75332*width, y: 0.36504*height))
        strokePath3.addCurve(to: CGPoint(x: 0.84408*width, y: 0.84048*height), control1: CGPoint(x: 0.79246*width, y: 0.61499*height), control2: CGPoint(x: 0.8125*width, y: 0.74365*height))
        strokePath3.addCurve(to: CGPoint(x: 0.95458*width, y: 0.9975*height), control1: CGPoint(x: 0.87058*width, y: 0.92175*height), control2: CGPoint(x: 0.90519*width, y: 0.98056*height))
        strokePath3.addLine(to: CGPoint(x: 0.04542*width, y: 0.9975*height))
        strokePath3.addCurve(to: CGPoint(x: 0.15592*width, y: 0.84048*height), control1: CGPoint(x: 0.09481*width, y: 0.98056*height), control2: CGPoint(x: 0.12942*width, y: 0.92175*height))
        strokePath3.addCurve(to: CGPoint(x: 0.22744*width, y: 0.48795*height), control1: CGPoint(x: 0.1875*width, y: 0.74365*height), control2: CGPoint(x: 0.20754*width, y: 0.61499*height))
        strokePath3.addCurve(to: CGPoint(x: 0.29384*width, y: 0.15301*height), control1: CGPoint(x: 0.24669*width, y: 0.36504*height), control2: CGPoint(x: 0.26518*width, y: 0.2437*height))
        strokePath3.addCurve(to: CGPoint(x: 0.42105*width, y: 0.0025*height), control1: CGPoint(x: 0.32245*width, y: 0.0625*height), control2: CGPoint(x: 0.36119*width, y: 0.0025*height))
        strokePath3.closeSubpath()
        // Direct conversion without the unneeded optional check
        let cgStroke = strokePath3.cgPath.copy(strokingWithWidth: 0.00188 * width,
                                                  lineCap: .butt,
                                                  lineJoin: .miter,
                                                  miterLimit: 1)
        path.addPath(Path(cgStroke))

        return path
    }
}

struct Arc: Shape {

    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        path.move(to: CGPoint(x: rect.minX - 1, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX + 1, y: rect.minY), control: CGPoint(x: rect.midX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX + 1, y: rect.maxY + 1))
        path.addLine(to: CGPoint(x: rect.minX - 1, y: rect.maxY + 1))
        path.closeSubpath()
        return path
    }
}

struct ArchShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let archHeight: CGFloat = rect.height * 0.85
        let archWidth:  CGFloat = rect.width  * 0.70
 
        path.move(to: CGPoint(x: 0, y: rect.maxY))
        path.addLine(to: CGPoint(x: 0, y: archHeight))
        path.addCurve(
            to: CGPoint(x: rect.midX - archWidth / 2, y: rect.minY + 20),
            control1: CGPoint(x: 0, y: archHeight - 40),
            control2: CGPoint(x: rect.midX - archWidth / 2 - 60, y: rect.minY + 20)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX + archWidth / 2, y: rect.minY + 20),
            control1: CGPoint(x: rect.midX - 30, y: rect.minY - 20),
            control2: CGPoint(x: rect.midX + 30, y: rect.minY - 20)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: archHeight),
            control1: CGPoint(x: rect.midX + archWidth / 2 + 60, y: rect.minY + 20),
            control2: CGPoint(x: rect.maxX, y: archHeight - 40)
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct SmoothSunWaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let midY = h * 0.5
        let amplitude = h * 0.35
        
        let startY = midY - sin(-CGFloat.pi / 2) * amplitude
        path.move(to: CGPoint(x: 0, y: startY))
        
        for x in stride(from: 0, through: w, by: 1) {
            let relativeX = x / w
            let angle = relativeX * (2 * .pi) - (.pi / 2)
            let y = midY - sin(angle) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        return path
    }
    
    static func point(at progress: CGFloat, width: CGFloat, height: CGFloat) -> CGPoint {
        let midY = height * 0.5
        let amplitude = height * 0.35
        let x = width * progress
        let angle = progress * (2 * .pi) - (.pi / 2)
        let y = midY - sin(angle) * amplitude
        return CGPoint(x: x, y: y)
    }
}
