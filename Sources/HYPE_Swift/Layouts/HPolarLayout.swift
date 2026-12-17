import Foundation

/// Points on a spiral.
public struct HPolarLayout: HIndexedLayout, Sendable {
    public var center: HVector
    /// How much further from the center each point is.
    public var length: Float
    /// The angle between points, in degrees.
    public var angleStep: Float
    /// For ``scale(at:)``: how much larger things get with every unit away from the center.
    public var scaleStep: Float?
    public var currentIndex = 0

    public init(center: HVector = .zero, length: Float = 1, angleStep: Float = 5.729578, scaleStep: Float? = nil) {
        self.center = center
        self.length = length
        self.angleStep = angleStep
        self.scaleStep = scaleStep
    }

    /// The angle of a point, in degrees.
    public func angle(at index: Int) -> Float {
        angleStep * Float(index)
    }

    /// The size to give what is at a point, with ``HDrawable/scale(by:)``. Without a ``scaleStep`` it is 1.
    public func scale(at index: Int) -> Float {
        scaleStep.map { HMath.flatDistance(center, point(at: index)) * $0 } ?? 1
    }

    public func point(at index: Int) -> HVector {
        let radius = Float(index) * length
        let radians = Float(index) * (angleStep * .pi / 180)
        return [radius * cos(radians) + center.x, radius * sin(radians) + center.y, center.z]
    }
}
