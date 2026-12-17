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
    public static let clear = HColor(gray: 0, alpha: 0)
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
