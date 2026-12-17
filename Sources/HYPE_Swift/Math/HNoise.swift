import Foundation

/// Smooth randomness: nearby inputs give nearby values from 0 to 1.
///
/// The same as Processing's `noise()`. With the same seed it returns the same values.
public final class HNoise: Sendable {
    /// A different noise every time the app starts. Behaviors and layouts use it unless given another.
    public static let shared = HNoise()

    public let seed: Int64
    private let values: [Float]
    private static let size = 4095

    // Processing looks its cosines up in steps of half a degree.
    private static let cosines: [Float] = (0..<720).map { cos(Float($0) * 0.5 * .pi / 180) }

    /// Creates a noise with a random seed.
    public convenience init() {
        self.init(seed: .random(in: 0..<(1 << 47)))
    }

    public init(seed: Int64) {
        self.seed = seed
        var random = JavaRandom(seed: seed)
        values = (0...Self.size).map { _ in random.nextFloat() }
    }

    public func value(_ x: Float, _ y: Float = 0, _ z: Float = 0) -> Float {
        let (x, y, z) = (abs(x), abs(y), abs(z))
        var (xi, yi, zi) = (Int(x), Int(y), Int(z))
        var (xf, yf, zf) = (x - Float(xi), y - Float(yi), z - Float(zi))
        var result: Float = 0
        var amplitude: Float = 0.5

        func curve(_ fraction: Float) -> Float {
            0.5 * (1 - Self.cosines[Int(fraction * 360) % 720])
        }
        for _ in 0..<4 {
            var offset = xi + (yi << 4) + (zi << 8)
            let (rx, ry) = (curve(xf), curve(yf))

            func layer(_ offset: Int) -> Float {
                var n1 = values[offset & Self.size]
                n1 += rx * (values[(offset + 1) & Self.size] - n1)
                var n2 = values[(offset + 16) & Self.size]
                n2 += rx * (values[(offset + 17) & Self.size] - n2)
                return n1 + ry * (n2 - n1)
            }
            var n = layer(offset)
            offset += 256
            n += curve(zf) * (layer(offset) - n)

            result += n * amplitude
            amplitude *= 0.5
            xi <<= 1
            xf *= 2
            yi <<= 1
            yf *= 2
            zi <<= 1
            zf *= 2
            if xf >= 1 { xi += 1; xf -= 1 }
            if yf >= 1 { yi += 1; yf -= 1 }
            if zf >= 1 { zi += 1; zf -= 1 }
        }
        return result
    }
}

/// The random numbers of Java's `java.util.Random`, so that seeds mean the same as in Processing.
struct JavaRandom {
    private var state: Int64

    init(seed: Int64) {
        state = (seed ^ 0x5DEECE66D) & ((1 << 48) - 1)
    }

    private mutating func next(bits: Int64) -> Int64 {
        state = (state &* 0x5DEECE66D &+ 0xB) & ((1 << 48) - 1)
        return state >> (48 - bits)
    }

    mutating func nextFloat() -> Float {
        Float(next(bits: 24)) / Float(1 << 24)
    }
}
