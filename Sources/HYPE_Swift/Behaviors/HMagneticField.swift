import Foundation

/// Turns drawables along the lines of a magnetic field, like compass needles.
public final class HMagneticField: HBehavior {
    /// One end of a magnet.
    public struct Pole: Hashable, Sendable {
        public var position: HVector
        /// Its strength: positive for a north pole, which pushes, and negative for a south pole, which pulls.
        public var polarity: Float

        public init(x: Float, y: Float, polarity: Float) {
            position = [x, y, 0]
            self.polarity = polarity
        }
    }

    public var poles: [Pole]
    public private(set) var targets: [HDrawable] = []

    public init(poles: [Pole] = []) {
        self.poles = poles
    }

    /// Adds a north and a south pole.
    public func addMagnet(north: SIMD2<Float>, south: SIMD2<Float>) {
        poles.append(Pole(x: north.x, y: north.y, polarity: 1))
        poles.append(Pole(x: south.x, y: south.y, polarity: -1))
    }

    public func addTarget(_ target: HDrawable) {
        guard !targets.contains(where: { $0 === target }) else { return }
        targets.append(target)
    }

    public func removeTarget(_ target: HDrawable) {
        targets.removeAll { $0 === target }
    }

    /// The direction and strength of the field at a point.
    public func force(at point: HVector) -> HVector {
        var result = HVector.zero
        for pole in poles {
            var offset = pole.polarity < 0 ? pole.position - point : point - pole.position
            offset.z = 0
            let distance = offset.magnitude / 5
            guard distance > 0 else { continue }
            result += offset.normalized * abs(pole.polarity) / distance
        }
        return result
    }

    /// The direction of the field at a point, in degrees.
    public func rotation(at point: HVector) -> Float {
        let force = force(at: point)
        return atan2(force.y, force.x) * 180 / .pi
    }

    public func run() {
        for target in targets { target.rotation.z = rotation(at: target.position) }
    }
}
