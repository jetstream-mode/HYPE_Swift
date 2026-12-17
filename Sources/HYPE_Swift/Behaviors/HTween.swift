/// Goes from one value to another, with a soft landing or a bounce.
public final class HTween: HValueBehavior {
    public var from: HVector
    public var to: HVector
    /// The share of the remaining way to go every frame. 1 is there at once.
    public var ease: Float
    /// How much speed it keeps from frame to frame. From about 0.9 on it bounces.
    public var spring: Float
    /// Called when it arrives. With ``points``, that is at each of them.
    public var onFinish: (() -> Void)?

    public private(set) var values: HVector = .zero
    public private(set) var isDone = false

    private var progress: Float = 0
    private var velocity: Float = 0
    private var points: [HVector] = []
    private var pointIndex = 0
    private var propertyTarget = HPropertyTarget(property: .position)

    public var target: HDrawable? {
        get { propertyTarget.drawable }
        set { propertyTarget.drawable = newValue }
    }
    public var property: HProperty {
        get { propertyTarget.property }
        set { propertyTarget.property = newValue }
    }

    public init(from: HVector = .zero, to: HVector = .zero, ease: Float = 1, spring: Float = 0) {
        self.from = from
        self.to = to
        self.ease = ease
        self.spring = spring
    }

    public convenience init(from: Float, to: Float, ease: Float = 1, spring: Float = 0) {
        self.init(from: HVector(repeating: from), to: HVector(repeating: to), ease: ease, spring: spring)
    }

    /// Goes from point to point, around and around without end.
    public convenience init(through points: [HVector], ease: Float = 1, spring: Float = 0) {
        self.init(from: points.first ?? .zero, to: points.dropFirst().first ?? points.first ?? .zero, ease: ease, spring: spring)
        self.points = points.count > 1 ? points : []
    }

    /// Starts over.
    public func restart() {
        (progress, velocity) = (0, 0)
        isDone = false
    }

    /// Starts again with other values.
    public func restart(from: HVector, to: HVector) {
        (self.from, self.to) = (from, to)
        restart()
    }

    public func restart(from: Float, to: Float) {
        restart(from: HVector(repeating: from), to: HVector(repeating: to))
    }

    public func run() {
        guard !isDone else { return }
        velocity = velocity * spring + (1 - progress) * ease
        progress += velocity
        // Steps this small do not show, and make sure that it arrives.
        let rounded = (progress * 512).rounded() / 512
        values = from + (to - from) * rounded
        propertyTarget.write(values)
        guard rounded == 1, (velocity * 512).rounded() == 0 else { return }
        if points.isEmpty {
            isDone = true
        } else {
            (progress, velocity) = (0, 0)
            pointIndex = (pointIndex + 1) % points.count
            from = points[pointIndex]
            to = points[(pointIndex + 1) % points.count]
        }
        onFinish?()
    }
}
