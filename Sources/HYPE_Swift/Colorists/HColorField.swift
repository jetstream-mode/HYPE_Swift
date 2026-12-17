import Foundation

/// Glowing spots of color. The nearer something is to a spot, the more it takes on its color.
public struct HColorField: HColorist, Sendable {
    public struct Spot: Hashable, Sendable {
        public var position: HVector
        public var color: HColor
        /// How far its color reaches, as a share of ``HColorField/maximumDistance``.
        public var radius: Float

        public init(x: Float, y: Float, color: HColor, radius: Float) {
            position = [x, y, 0]
            self.color = color
            self.radius = radius
        }
    }

    public var spots: [Spot]
    /// How far a spot with a radius of 1 reaches.
    public var maximumDistance: Float
    public var parts: HColorParts
    /// Whether alpha changes too, and not just the color.
    public var appliesAlpha = false

    public init(maximumDistance: Float, spots: [Spot] = [], parts: HColorParts = .all) {
        self.maximumDistance = maximumDistance
        self.spots = spots
        self.parts = parts
    }

    /// Creates a field where a radius of 1 reaches across a whole stage of this size.
    public init(width: Float, height: Float, spots: [Spot] = [], parts: HColorParts = .all) {
        self.init(maximumDistance: (width * width + height * height).squareRoot(), spots: spots, parts: parts)
    }

    public func color(at point: HVector, base: HColor) -> HColor? {
        var result = SIMD4<Float>.zero
        for spot in spots {
            let limit = maximumDistance * spot.radius
            let share = limit > 0 ? min(HMath.flatDistance(point, spot.position) / limit, 1) : 1
            let color = spot.color.vector + (base.vector - spot.color.vector) * share
            result = SIMD4(max(result.x, color.x), max(result.y, color.y), max(result.z, color.z), max(result.w, color.w))
        }
        if !appliesAlpha { result.w = base.alpha }
        return HColor(vector: result)
    }
}
