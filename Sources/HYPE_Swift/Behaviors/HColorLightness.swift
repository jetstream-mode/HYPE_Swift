/// Turns how light an image is, at some place, into a value.
public final class HColorLightness: HValueBehavior {
    public enum Measure: Sendable {
        /// Halfway between the strongest and the weakest of red, green and blue.
        case lightness
        /// The strongest of red, green and blue.
        case brightness
    }

    public var bitmap: HBitmap
    /// The values for black.
    public var from: HVector
    /// The values for white.
    public var to: HVector
    public var measure: Measure
    /// Added to the result.
    public var relativeValue: HVector = .zero
    /// The place to look at. With a ``target``, it follows that.
    public var position: HVector = .zero

    public private(set) var values: HVector = .zero
    /// The lightness itself, from 0 to 1.
    public private(set) var rawValue: Float = 0

    private var propertyTarget = HPropertyTarget(property: .scale)

    public var target: HDrawable? {
        get { propertyTarget.drawable }
        set { propertyTarget.drawable = newValue }
    }
    public var property: HProperty {
        get { propertyTarget.property }
        set { propertyTarget.property = newValue }
    }

    public init(_ bitmap: HBitmap, from: HVector, to: HVector, measure: Measure = .lightness) {
        self.bitmap = bitmap
        self.from = from
        self.to = to
        self.measure = measure
    }

    public convenience init(_ bitmap: HBitmap, from: Float, to: Float, measure: Measure = .lightness) {
        self.init(bitmap, from: HVector(repeating: from), to: HVector(repeating: to), measure: measure)
    }

    public func run() {
        if let target { position = target.position }
        run(at: position)
        propertyTarget.write(values)
    }

    /// Updates the values for a place.
    public func run(at point: HVector) {
        position = point
        let color = bitmap[Int(point.x.rounded()), Int(point.y.rounded())]
        rawValue = measure == .lightness ? color.lightness : color.brightness
        values = from + (to - from) * rawValue + relativeValue
    }
}
