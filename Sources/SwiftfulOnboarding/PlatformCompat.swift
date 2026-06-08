//
//  PlatformCompat.swift
//  SwiftfulOnboarding
//
//  Cross-platform shims so SwiftfulOnboarding builds on macOS as well as iOS.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// MARK: - Screen metrics

var platformScreenWidth: CGFloat {
    #if canImport(UIKit)
    return UIScreen.main.bounds.width
    #elseif canImport(AppKit)
    return NSScreen.main?.frame.width ?? 1280
    #else
    return 1280
    #endif
}

var platformScreenHeight: CGFloat {
    #if canImport(UIKit)
    return UIScreen.main.bounds.height
    #elseif canImport(AppKit)
    return NSScreen.main?.frame.height ?? 800
    #else
    return 800
    #endif
}

/// Whether the current device is an iPad. Always `false` on macOS.
var platformIsIPad: Bool {
    #if canImport(UIKit)
    return UIDevice.current.userInterfaceIdiom == .pad
    #else
    return false
    #endif
}

// MARK: - Keyboard type

#if canImport(UIKit)
public typealias OnbKeyboardType = UIKeyboardType
#else
/// macOS stand-in for `UIKeyboardType` (no effect on macOS text fields).
public enum OnbKeyboardType: Sendable {
    case `default`
    case asciiCapable
    case numbersAndPunctuation
    case URL
    case numberPad
    case phonePad
    case namePhonePad
    case emailAddress
    case decimalPad
    case twitter
    case webSearch
    case asciiCapableNumberPad
}
#endif

// MARK: - System background color

extension Color {
    /// Cross-platform system background color.
    static var onbSystemBackground: Color {
        #if canImport(UIKit)
        return Color(.systemBackground)
        #elseif canImport(AppKit)
        return Color(NSColor.windowBackgroundColor)
        #else
        return Color.white
        #endif
    }
}

// MARK: - Wheel pickers (iOS-only style; macOS falls back)

extension View {
    /// Applies the wheel date-picker style on iOS; graphical on macOS (no wheel).
    @ViewBuilder
    func onbWheelDatePickerStyle() -> some View {
        #if os(iOS) || os(watchOS)
        self.datePickerStyle(.wheel)
        #else
        self.datePickerStyle(.graphical)
        #endif
    }

    /// Applies the wheel picker style on iOS; menu on macOS (no wheel).
    @ViewBuilder
    func onbWheelPickerStyle() -> some View {
        #if os(iOS) || os(watchOS)
        self.pickerStyle(.wheel)
        #else
        self.pickerStyle(.menu)
        #endif
    }
}

// MARK: - Rounded corners (UIBezierPath-free)

/// Cross-platform replacement for `UIRectCorner`.
public struct OnbRectCorner: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    public static let topLeft = OnbRectCorner(rawValue: 1 << 0)
    public static let topRight = OnbRectCorner(rawValue: 1 << 1)
    public static let bottomLeft = OnbRectCorner(rawValue: 1 << 2)
    public static let bottomRight = OnbRectCorner(rawValue: 1 << 3)
    public static let allCorners: OnbRectCorner = [.topLeft, .topRight, .bottomLeft, .bottomRight]
}

/// A shape that rounds a specified subset of corners, implemented purely with
/// SwiftUI `Path` so it works on every platform.
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: OnbRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let r = min(radius, min(rect.width, rect.height) / 2)
        let tl = corners.contains(.topLeft) ? r : 0
        let tr = corners.contains(.topRight) ? r : 0
        let bl = corners.contains(.bottomLeft) ? r : 0
        let br = corners.contains(.bottomRight) ? r : 0

        var path = Path()
        path.move(to: CGPoint(x: rect.minX + tl, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        path.addArc(center: CGPoint(x: rect.maxX - tr, y: rect.minY + tr), radius: tr,
                    startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        path.addArc(center: CGPoint(x: rect.maxX - br, y: rect.maxY - br), radius: br,
                    startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX + bl, y: rect.maxY))
        path.addArc(center: CGPoint(x: rect.minX + bl, y: rect.maxY - bl), radius: bl,
                    startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tl))
        path.addArc(center: CGPoint(x: rect.minX + tl, y: rect.minY + tl), radius: tl,
                    startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.closeSubpath()
        return path
    }
}
