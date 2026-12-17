import Foundation

/// Wanders at random between two values, and ends up where it started, over and over.
///
/// It walks in a circle over an ``HNoise`` map.
public final class HNoiseLoop: HValueBehavior {
    public var from: HVector
    public var to: HVector
    /// The length of the loop, in seconds at 60 frames a second.
    public var loopLength: Float
    /// The size of the circle. A larger one has more ups and downs.
    public var radius: Float = 100
    /// How fast the noise changes along x and y. Small values are smooth.
    public var detail: SIMD2<Float> = [0.005, 0.005]
    /// Where on the map the circle is. Loops with different offsets go their own way.
    public var offset: SIMD2<Float> = .zero
    /// The number of frames it has come around the circle.
    public var step: Int
    public var isClockwise = true
    /// Pulls values to the ends, from -1 to 1, or `nil` to leave them. 0.3 is a good start.
    public var contrast: Float?
    /// Added to the result.
    public var relativeValue: HVector = .zero
    public var noise: HNoise

    public private(set) var values: HVector = .zero
    /// The noise itself, from 0 to 1.
    public private(set) var rawValue: Float = 0

    private var propertyTarget = HPropertyTarget(property: .y)

    public var target: HDrawable? {
        get { propertyTarget.drawable }
        set { propertyTarget.drawable = newValue }
    }
    public var property: HProperty {
        get { propertyTarget.property }
        set { propertyTarget.property = newValue }
    }

    public init(from: HVector, to: HVector, loopLength: Float = 5, step: Int = 0, noise: HNoise = .shared) {
        self.from = from
        self.to = to
        self.loopLength = loopLength
        self.step = step
        self.noise = noise
    }

    public convenience init(from: Float, to: Float, loopLength: Float = 5, step: Int = 0, noise: HNoise = .shared) {
        self.init(
            from: HVector(repeating: from), to: HVector(repeating: to), loopLength: loopLength, step: step, noise: noise
        )
    }

    public func copy() -> HNoiseLoop {
        let copy = HNoiseLoop(from: from, to: to, loopLength: loopLength, step: step, noise: noise)
        copy.radius = radius
        copy.detail = detail
        copy.offset = offset
        copy.isClockwise = isClockwise
        copy.contrast = contrast
        copy.relativeValue = relativeValue
        copy.property = property
        return copy
    }

    public func run() {
        let radians = Float(step) * (2 * .pi / (loopLength * 60))
        let place = SIMD2(cos(radians), sin(radians)) * radius * detail + offset
        rawValue = noise.value(place.x, place.y)
        if let contrast {
            let amount = min(max(contrast, -1), 1) * 255
            let factor = 259 * (amount + 255) / (255 * (259 - amount))
            rawValue = min(max(factor * (rawValue - 0.5) + 0.5, 0), 1)
        }
        values = from + (to - from) * rawValue + relativeValue
        step += isClockwise ? 1 : -1
        propertyTarget.write(values)
    }
}
