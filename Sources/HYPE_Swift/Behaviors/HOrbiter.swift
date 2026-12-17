import Foundation

/// Goes around in a circle.
public final class HOrbiter: HBehavior {
    /// The middle of the circle. With a ``parent``, it follows that.
    public var center: HVector
    public var radius: Float
    /// How many degrees to go every frame. Negative values go counterclockwise.
    public var speed: Float
    /// The angle it goes to next, in degrees. 0 is on the right.
    public var angle: Float
    /// Another orbiter to go around, like a moon around a planet. It runs along with this one, unless it was run already.
    public var parent: HOrbiter? {
        didSet { parentRuns = parent?.runs ?? 0 }
    }
    /// Moves along with ``position``.
    public var target: HDrawable?
    /// Whether the target turns as it goes around.
    public var rotatesTarget = false

    public private(set) var position: HVector

    private var runs = 0
    /// How often the parent had run when this one last did, so that children can share a parent.
    private var parentRuns = 0

    public init(
        center: HVector = .zero, radius: Float = 100, speed: Float = 1, angle: Float = 0, parent: HOrbiter? = nil
    ) {
        self.center = center
        self.radius = radius
        self.speed = speed
        self.angle = angle
        self.parent = parent
        parentRuns = parent?.runs ?? 0
        position = center
    }

    public func run() {
        runs += 1
        if let parent {
            if parent.runs == parentRuns { parent.run() }
            parentRuns = parent.runs
            center = parent.position
        }
        let radians = angle * .pi / 180
        position = [cos(radians) * radius + center.x, sin(radians) * radius + center.y, center.z]
        target?.position = position
        if rotatesTarget { target?.rotation.z = angle }
        angle += speed
    }
}
