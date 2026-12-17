/// A value that grows when two things come near each other, with a bounce.
public final class HProximity: HValueBehavior {
    /// The value when they are apart.
    public var minimum: Float
    /// The value when they are at the same place.
    public var maximum: Float
    /// How near they have to be.
    public var radius: Float
    /// How much speed the value keeps from frame to frame.
    public var spring: Float
    public var ease: Float
    /// What the ``target`` can come near to.
    public weak var neighbor: HDrawable?

    public private(set) var values: HVector
    private var speed: Float = 0
    private var propertyTarget = HPropertyTarget(property: .alpha)

    public var target: HDrawable? {
        get { propertyTarget.drawable }
        set { propertyTarget.drawable = newValue }
    }
    public var property: HProperty {
        get { propertyTarget.property }
        set { propertyTarget.property = newValue }
    }

    public init(minimum: Float = 50 / 255, maximum: Float = 1, radius: Float = 100, spring: Float = 0.9, ease: Float = 0.3) {
        self.minimum = minimum
        self.maximum = maximum
        self.radius = radius
        self.spring = spring
        self.ease = ease
        values = HVector(repeating: minimum)
    }

    /// Compares the ``target`` and the ``neighbor``, and changes the target.
    public func run() {
        guard let target, let neighbor else { return }
        run(from: target.position, to: neighbor.position)
        propertyTarget.write(values)
    }

    /// Updates the value for two places. Depth does not count.
    public func run(from point: HVector, to other: HVector) {
        let offset = point - other
        let distanceSquared = offset.x * offset.x + offset.y * offset.y
        let radiusSquared = radius * radius
        let goal = distanceSquared < radiusSquared
            ? (1 - distanceSquared / radiusSquared) * (maximum - minimum) + minimum : minimum
        speed = speed * spring + (goal - value) * ease
        values = HVector(repeating: value + speed)
    }
}
