/// Forces that pull drawables in, or push them away, while the drawables are
/// inside the reach of a force. A drawable that no force reaches glides back
/// to where it started.
///
/// Place a drawable **before** adding it: the spot it has at that moment is
/// its home. Whether a force reaches a drawable depends on its home, not on
/// where it has moved to. Then, every frame, call ``run()`` and draw the targets.
public final class HAttractor: HBehavior {
    /// The forces at work. Change them whenever you like, for example
    /// `attractor.forces[0].position = sketch.touchLocation`.
    public var forces: [HAttractionForce]

    /// Paints every target that is on the move red.
    public var isDebugEnabled = false

    private var targets: [Target] = []

    public init(forces: [HAttractionForce] = []) {
        self.forces = forces
    }

    /// The number of drawables being moved.
    public var targetCount: Int { targets.count }

    /// Starts moving a drawable.
    /// - Parameters:
    ///   - maxSpeed: The furthest it moves in one frame.
    ///   - maxForce: How quickly it can change speed and direction. Low values glide and overshoot.
    public func addTarget(_ drawable: HDrawable, maxSpeed: Float = 5, maxForce: Float = 0.1) {
        targets.append(Target(drawable, maxSpeed: maxSpeed, maxForce: maxForce))
    }

    /// Stops moving a drawable. It stays where it is.
    public func removeTarget(_ drawable: HDrawable) {
        targets.removeAll { $0.drawable === drawable }
    }

    /// Makes the spot a drawable is at right now its home.
    public func resetOrigin(of drawable: HDrawable) {
        for index in targets.indices where targets[index].drawable === drawable {
            targets[index].origin = drawable.position
            targets[index].location = drawable.position
        }
    }

    /// Moves every target by one frame.
    public func run() {
        for index in targets.indices {
            let origin = targets[index].origin
            var push = HVector.zero
            for force in forces {
                push += force.push(at: origin)
            }
            targets[index].move(toward: origin + push, debug: isDebugEnabled)
        }
    }
}

/// A point that pulls in, or pushes away, everything within its radius.
public struct HAttractionForce: Hashable, Sendable {
    public enum Mode: Hashable, Sendable {
        case attract
        case repel
    }

    public var position: HVector
    /// How far the force reaches.
    public var radius: Float
    public var mode: Mode

    public init(position: HVector, radius: Float, mode: Mode = .attract) {
        self.position = position
        self.radius = radius
        self.mode = mode
    }

    public init(x: Float, y: Float, z: Float = 0, radius: Float, mode: Mode = .attract) {
        self.init(position: HVector(x, y, z), radius: radius, mode: mode)
    }

    /// How far a drawable whose home is `origin` gets moved away from it.
    fileprivate func push(at origin: HVector) -> HVector {
        let away = origin - position
        let distance = away.magnitude
        guard distance <= radius else { return .zero }
        switch mode {
        case .attract: return position - origin
        case .repel: return away.normalized * (radius - distance)
        }
    }
}

extension HAttractor {
    private struct Target {
        let drawable: HDrawable
        let originalFill: HColor?
        let maxSpeed: Float
        let maxForce: Float
        var origin: HVector
        var location: HVector
        var velocity = HVector.zero

        init(_ drawable: HDrawable, maxSpeed: Float, maxForce: Float) {
            self.drawable = drawable
            self.maxSpeed = maxSpeed
            self.maxForce = maxForce
            originalFill = drawable.fill
            origin = drawable.position
            location = drawable.position
        }

        mutating func move(toward destination: HVector, debug: Bool) {
            let path = destination - location
            let distance = path.magnitude

            guard distance > 0.01 else {
                if debug { drawable.fill = originalFill }
                return
            }

            // Full speed ahead, easing off over the last 50 units.
            let speed = distance < 50 ? maxSpeed * (distance / 50) : maxSpeed
            let steer = (path.normalized * speed - velocity).limited(to: maxForce)

            velocity = (velocity + steer).limited(to: maxSpeed)
            location += velocity
            drawable.position = location
            if debug { drawable.fill = .red }
        }
    }
}
