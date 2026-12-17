import Foundation

/// Helpers for numbers.
public enum HMath {
    /// Converts a value from one range to another, like Processing's `map()`.
    public static func map(
        _ value: Float, from low: Float, _ high: Float, to newLow: Float, _ newHigh: Float
    ) -> Float {
        newLow + (newHigh - newLow) * (value - low) / (high - low)
    }

    /// The distance between two points, leaving out z.
    static func flatDistance(_ a: HVector, _ b: HVector) -> Float {
        let (w, h) = (b.x - a.x, b.y - a.y)
        return (w * w + h * h).squareRoot()
    }

    static func rotate(_ point: SIMD2<Float>, degrees: Float) -> SIMD2<Float> {
        let radians = degrees * .pi / 180
        let (s, c) = (sin(radians), cos(radians))
        return [point.x * c - point.y * s, point.x * s + point.y * c]
    }

    /// Points along a curve, without its start.
    static func quadraticCurve(
        from a: SIMD2<Float>, _ control: SIMD2<Float>, to b: SIMD2<Float>, steps: Int
    ) -> [SIMD2<Float>] {
        (1...max(steps, 1)).map { step in
            let t = Float(step) / Float(max(steps, 1))
            let s = 1 - t
            let first = s * s * a
            let second = 2 * s * t * control
            return first + second + t * t * b
        }
    }

    /// Points along a curve, without its start.
    static func cubicCurve(
        from a: SIMD2<Float>, _ control1: SIMD2<Float>, _ control2: SIMD2<Float>, to b: SIMD2<Float>, steps: Int
    ) -> [SIMD2<Float>] {
        (1...max(steps, 1)).map { step in
            let t = Float(step) / Float(max(steps, 1))
            let s = 1 - t
            let first = s * s * s * a
            let second = 3 * s * s * t * control1
            let third = 3 * s * t * t * control2
            return first + second + third + t * t * t * b
        }
    }
}
