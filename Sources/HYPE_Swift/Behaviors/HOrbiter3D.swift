import Foundation

/// Goes around a sphere.
public final class HOrbiter3D: HBehavior {
    /// The middle of the sphere. With a ``parent``, it follows that.
    public var center: HVector
    public var radius: Float
    /// How many degrees to go along the orbit every frame.
    public var speed: Float
    /// How many degrees the orbit itself turns every frame.
    public var orbitSpeed: Float
    /// The place on the orbit, in degrees. At 0 it is nearest to the viewer.
    public var angle: Float
    /// How far the orbit is turned around the z axis, in degrees.
    public var orbitAngle: Float
    /// Another orbiter to go around. It runs along with this one, unless it was run already.
    public var parent: HOrbiter3D? {
        didSet { parentRuns = parent?.runs ?? 0 }
    }
    /// Moves along with ``position``.
    public var target: (any HLocatable)?

    public private(set) var position: HVector

    private var runs = 0
    /// How often the parent had run when this one last did, so that children can share a parent.
    private var parentRuns = 0

    public init(
        center: HVector = .zero, radius: Float = 250, speed: Float = 1, orbitSpeed: Float = 0,
        angle: Float = 0, orbitAngle: Float = 0, parent: HOrbiter3D? = nil
    ) {
        self.center = center
        self.radius = radius
        self.speed = speed
        self.orbitSpeed = orbitSpeed
        self.angle = angle
        self.orbitAngle = orbitAngle
        self.parent = parent
        parentRuns = parent?.runs ?? 0
        position = center
    }

    /// Where it goes the next time it runs, if its parent stays where it is.
    public var nextPosition: HVector {
        let (s, t) = (orbitAngle * .pi / 180, angle * .pi / 180)
        let center = parent?.position ?? center
        return [radius * cos(s) * sin(t) + center.x, radius * sin(s) * sin(t) + center.y, radius * cos(t) + center.z]
    }

    public func run() {
        runs += 1
        if let parent {
            if parent.runs == parentRuns { parent.run() }
            parentRuns = parent.runs
            center = parent.position
        }
        position = nextPosition
        target?.position = position
        orbitAngle += orbitSpeed
        angle += speed
    }
}
