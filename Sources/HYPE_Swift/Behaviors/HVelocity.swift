import Foundation

/// Moves at a steady speed, or with acceleration, such as gravity.
public final class HVelocity: HBehavior {
    public var position: HVector
    /// How far it goes every frame.
    public var velocity: HVector
    /// What is added to the velocity every frame.
    public var acceleration: HVector
    /// Moves along with ``position``.
    public var target: (any HLocatable)? {
        didSet { if let target { position = target.position } }
    }

    public init(position: HVector = .zero, velocity: HVector = .zero, acceleration: HVector = .zero) {
        self.position = position
        self.velocity = velocity
        self.acceleration = acceleration
    }

    /// A direction and speed, for ``velocity`` or ``acceleration``. 0 degrees is to the right, and 90 is down.
    public static func vector(_ length: Float, degrees: Float) -> HVector {
        let radians = degrees * .pi / 180
        return [length * cos(radians), length * sin(radians), 0]
    }

    /// Sets the velocity so that it arrives at a point after a number of frames, with the current acceleration.
    public func launch(to goal: HVector, frames: Int) {
        guard frames > 0 else { return }
        let steps = Float(frames * (frames - 1)) / 2
        velocity = (goal - (target?.position ?? position) - acceleration * steps) / Float(frames)
    }

    public func run() {
        if let target { position = target.position }
        position += velocity
        velocity += acceleration
        target?.position = position
    }
}
