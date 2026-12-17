/// A set of colors to pick from at random. List a color more than once to see it more often.
public struct HColorPool: HColorist, Sendable {
    public var colors: [HColor]
    public var parts: HColorParts

    public init(_ colors: [HColor] = [], parts: HColorParts = .all) {
        self.colors = colors
        self.parts = parts
    }

    /// Creates a pool from colors such as `0xFF3300`.
    public init(hex colors: UInt32..., parts: HColorParts = .all) {
        self.init(colors.map { HColor(hex: $0) }, parts: parts)
    }

    /// Adds a color, `count` times.
    public mutating func add(_ color: HColor, count: Int = 1) {
        colors += Array(repeating: color, count: max(count, 0))
    }

    /// Any of the colors, or a clear one if there are none.
    public func randomColor() -> HColor {
        colors.randomElement() ?? .clear
    }

    /// Always the same color for the same seed.
    public func color(seed: Int) -> HColor {
        guard !colors.isEmpty else { return .clear }
        var random = JavaRandom(seed: Int64(seed))
        let index = Int(random.nextFloat() * Float(colors.count))
        return colors[min(index, colors.count - 1)]
    }

    /// The color at an index. After the last color it starts over.
    public subscript(index: Int) -> HColor {
        guard !colors.isEmpty else { return .clear }
        let rest = index % colors.count
        return colors[rest < 0 ? rest + colors.count : rest]
    }

    public func color(at point: HVector, base: HColor) -> HColor? {
        colors.randomElement()
    }
}
