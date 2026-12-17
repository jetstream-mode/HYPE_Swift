import Foundation

/// Points around a circle.
public struct HCircleLayout: HIndexedLayout, Sendable {
    public var center: HVector
    public var radius: Float
    /// The angle between points, in degrees.
    public var angleStep: Float
    /// The angle of the first point, in degrees. 0 is on the right, and angles grow clockwise.
    public var startAngle: Float
    /// How far points can be off the circle, or `nil` for a perfect one.
    public var noiseAmount: Float?
    /// How much the noise changes from point to point.
    public var noiseStep: Float = 0.1
    public var noise = HNoise.shared
    public var currentIndex = 0

    public init(
        center: HVector = .zero, radius: Float = 100, angleStep: Float = 60, startAngle: Float = 0,
        noiseAmount: Float? = nil
    ) {
        self.center = center
        self.radius = radius
        self.angleStep = angleStep
        self.startAngle = startAngle
        self.noiseAmount = noiseAmount
    }

    /// The angle of a point, in degrees. Use it to turn drawables along with the circle.
    public func angle(at index: Int) -> Float {
        startAngle + angleStep * Float(index)
    }

    public func point(at index: Int) -> HVector {
        let radians = angle(at: index) * .pi / 180
        var radius = radius
        if let noiseAmount { radius += noiseAmount * (noise.value(noiseStep * Float(index)) * 2 - 1) }
        return [radius * cos(radians) + center.x, radius * sin(radians) + center.y, center.z]
    }
}
