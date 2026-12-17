/// Follows a point, such as the finger.
public final class HFollow: HBehavior {
    /// The share of the remaining way to go every frame. 1 is there at once.
    public var ease: Float
    /// How much speed it keeps from frame to frame. From about 0.9 on it swings past.
    public var spring: Float
    /// Where to go, or `nil` to stay. Update it every frame to follow something that moves.
    public var goal: HVector?
    /// Moves along with ``position``.
    public var target: (any HLocatable)? {
        didSet { if let target { position = target.position } }
    }
    public var position: HVector

    private var velocity: HVector = .zero

    public init(position: HVector = .zero, ease: Float = 1, spring: Float = 0, goal: HVector? = nil) {
        self.position = position
        self.ease = ease
        self.spring = spring
        self.goal = goal
    }

    public func run() {
        guard let goal else { return }
        if let target { position = target.position }
        velocity = velocity * spring + (goal - position) * ease
        position += velocity
        target?.position = position
    }
}
