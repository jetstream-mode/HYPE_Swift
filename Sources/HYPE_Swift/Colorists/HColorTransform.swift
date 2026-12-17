/// Changes colors by multiplying their components, and then adding to them.
public struct HColorTransform: HColorist, Sendable {
    /// What red, green, blue and alpha are multiplied by.
    public var factors: SIMD4<Float>
    /// What is added after that. 1 is a whole component.
    public var offsets: SIMD4<Float>
    public var parts: HColorParts

    public init(
        factors: SIMD4<Float> = SIMD4(repeating: 1), offsets: SIMD4<Float> = .zero, parts: HColorParts = .all
    ) {
        self.factors = factors
        self.offsets = offsets
        self.parts = parts
    }

    /// Adds another change to this one.
    public mutating func merge(_ other: HColorTransform) {
        factors *= other.factors
        offsets += other.offsets
    }

    public func color(from color: HColor) -> HColor {
        HColor(vector: color.vector * factors + offsets)
    }

    public func color(at point: HVector, base: HColor) -> HColor? {
        color(from: base)
    }
}
