import SwiftUI
import UIKit

/// An RGBA color with components from 0 to 1.
public struct HColor: Hashable, Sendable {
    public var red: Float
    public var green: Float
    public var blue: Float
    public var alpha: Float

    public init(red: Float, green: Float, blue: Float, alpha: Float = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    /// Creates a gray, from 0 (black) to 1 (white).
    public init(gray: Float, alpha: Float = 1) {
        self.init(red: gray, green: gray, blue: gray, alpha: alpha)
    }

    /// Creates a color from its hue, saturation and brightness, each from 0 to 1. Hues go around, so 1 is red like 0.
    public init(hue: Float, saturation: Float, brightness: Float, alpha: Float = 1) {
        let sector = (hue - hue.rounded(.down)) * 6
        func component(_ offset: Float) -> Float {
            let k = (offset + sector).truncatingRemainder(dividingBy: 6)
            return brightness * (1 - saturation * max(0, min(k, 4 - k, 1)))
        }
        self.init(red: component(5), green: component(3), blue: component(1), alpha: alpha)
    }

    /// Creates a color from a `0xRRGGBB` value.
    public init(hex: UInt32, alpha: Float = 1) {
        self.init(
            red: Float((hex >> 16) & 0xFF) / 255,
            green: Float((hex >> 8) & 0xFF) / 255,
            blue: Float(hex & 0xFF) / 255,
            alpha: alpha
        )
    }

    public static let white = HColor(gray: 1)
    public static let black = HColor(gray: 0)
    public static let red = HColor(hex: 0xFF0000)
    public static let green = HColor(hex: 0x00FF00)
    public static let blue = HColor(hex: 0x0000FF)
    public static let cyan = HColor(hex: 0x00FFFF)
    public static let magenta = HColor(hex: 0xFF00FF)
    public static let yellow = HColor(hex: 0xFFFF00)
    public static let lightGray = HColor(hex: 0xC0C0C0)
    public static let gray = HColor(hex: 0x808080)
    public static let darkGray = HColor(hex: 0x404040)
    public static let clear = HColor(gray: 0, alpha: 0)

    /// The same color with another alpha.
    public func opacity(_ alpha: Float) -> HColor {
        HColor(red: red, green: green, blue: blue, alpha: alpha)
    }

    var vector: SIMD4<Float> { [red, green, blue, alpha] }

    init(vector: SIMD4<Float>) {
        let v = vector.clamped(lowerBound: .zero, upperBound: SIMD4(repeating: 1))
        self.init(red: v.x, green: v.y, blue: v.z, alpha: v.w)
    }

    /// The largest component, as in hue, saturation and brightness.
    public var brightness: Float { max(red, green, blue) }

    /// Halfway between the largest and the smallest component, as in hue, saturation and lightness.
    public var lightness: Float { (max(red, green, blue) + min(red, green, blue)) / 2 }
}

extension HColor {
    /// Color components as the shaders expect them: multiplied by alpha.
    func premultiplied(by opacity: Float = 1) -> SIMD4<Float> {
        let a = alpha * opacity
        return SIMD4(red * a, green * a, blue * a, a)
    }
}

extension Color {
    public init(_ color: HColor) {
        self.init(
            .sRGB,
            red: Double(color.red),
            green: Double(color.green),
            blue: Double(color.blue),
            opacity: Double(color.alpha)
        )
    }
}

extension UIColor {
    public convenience init(_ color: HColor) {
        self.init(
            red: CGFloat(color.red),
            green: CGFloat(color.green),
            blue: CGFloat(color.blue),
            alpha: CGFloat(color.alpha)
        )
    }
}
