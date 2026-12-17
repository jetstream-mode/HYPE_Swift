import Foundation

/// Points on a sphere.
///
/// There is room for ``pointsPerLayer`` of them. More points go on another sphere; see ``Growth``.
public struct HSphereLayout: HIndexedLayout, Sendable {
    public enum Arrangement: Hashable, Sendable {
        /// Like the crossings of latitudes and longitudes on a globe.
        case grid(columns: Int, rows: Int)
        /// On a spiral from pole to pole, evenly spread. With another `turns` than 6 other patterns appear.
        case spiral(points: Int, turns: Float = 6)
        /// In rows, with fewer points on the rows near the poles.
        case proportional(detail: Int)
    }

    /// Where the sphere after a full one goes.
    public enum Growth: Hashable, Sendable {
        /// Around the last one. `nil` makes it larger by the radius of the first.
        case outward(by: Float? = nil)
        case inward(by: Float)
        /// Next to the last one. The vector is the number of diameters to move, such as `[1, 0, 0]`.
        case shifted(HVector)
    }

    public var center: HVector
    public var radius: Float
    public var arrangement: Arrangement { didSet { updateAngles() } }
    /// Leaves the poles free.
    public var skipsPoles = false { didSet { updateAngles() } }
    /// Shifts every other row by half a step, like bricks.
    public var offsetsRows = false { didSet { updateAngles() } }
    public var growth = Growth.outward()
    /// For `.proportional`: the part from top to bottom to use, in degrees.
    public var verticalRange: ClosedRange<Float> = 0...180 { didSet { updateAngles() } }
    /// For `.proportional`: the part of the way around to use, in degrees.
    public var horizontalRange: ClosedRange<Float> = 0...360 { didSet { updateAngles() } }
    public var currentIndex = 0

    /// For `.proportional`: for each point, the angle from the top and the angle around.
    private var angles: [SIMD2<Float>] = []

    public init(
        center: HVector = .zero, radius: Float = 100, arrangement: Arrangement = .grid(columns: 10, rows: 10),
        skipsPoles: Bool = false, offsetsRows: Bool = false, growth: Growth = .outward()
    ) {
        self.center = center
        self.radius = radius
        self.arrangement = arrangement
        self.skipsPoles = skipsPoles
        self.offsetsRows = offsetsRows
        self.growth = growth
        updateAngles()
    }

    /// The number of points that fit on one sphere.
    public var pointsPerLayer: Int {
        switch arrangement {
        case .grid(let columns, let rows): Swift.max(columns, 1) * Swift.max(rows, 1)
        case .spiral(let points, _): Swift.max(points, 1)
        case .proportional: Swift.max(angles.count, 1)
        }
    }

    public func point(at index: Int) -> HVector {
        let layer = index / pointsPerLayer
        let (center, radius) = sphere(layer)
        return direction(at: index % pointsPerLayer) * radius + center
    }

    private func sphere(_ layer: Int) -> (center: HVector, radius: Float) {
        switch growth {
        case .outward(let step): (center, radius + (step ?? radius) * Float(layer))
        case .inward(let step): (center, radius - step * Float(layer))
        case .shifted(let diameters): (center + diameters * radius * 2 * Float(layer), radius)
        }
    }

    private func direction(at index: Int) -> HVector {
        switch arrangement {
        case .grid(let columns, let rows):
            let (columns, rows) = (Swift.max(columns, 1), Swift.max(rows, 1))
            let (column, row) = (index % columns, index / columns)
            let latitude = skipsPoles || rows == 1
                ? HMath.map(Float(row), from: -1, Float(rows), to: -.pi / 2, .pi / 2)
                : HMath.map(Float(row), from: 0, Float(rows - 1), to: -.pi / 2, .pi / 2)
            var longitude = Float(column) / Float(columns) * 2 * .pi
            if offsetsRows, row % 2 > 0 { longitude += .pi / Float(columns) }
            return [cos(latitude) * cos(longitude), sin(latitude), cos(latitude) * sin(longitude)]
        case .spiral(let points, let turns):
            let step = 2 / Float(Swift.max(points, 1))
            let y = Float(index) * step - 1 + step / 3
            let r = Swift.max(1 - y * y, 0).squareRoot()
            let angle = Float(index) * (.pi * (3 - Float(5).squareRoot())) * turns
            return HVector(cos(angle) * r, y, sin(angle) * r).normalized
        case .proportional:
            guard angles.indices.contains(index) else { return [0, 1, 0] }
            let angle = angles[index]
            let latitude = angle.x - .pi / 2
            return [cos(latitude) * cos(angle.y), sin(latitude), cos(latitude) * sin(angle.y)]
        }
    }

    private mutating func updateAngles() {
        angles = []
        guard case .proportional(var detail) = arrangement else { return }
        detail = Swift.max(detail, 5)
        func radians(_ degrees: Float) -> Float { degrees * .pi / 180 }
        let (top, bottom) = (radians(verticalRange.lowerBound), radians(verticalRange.upperBound))
        let (start, end) = (radians(horizontalRange.lowerBound), radians(horizontalRange.upperBound))
        for row in 0...detail {
            let phi = top + Float(row) * ((bottom - top) / Float(detail))
            var step = 1 / (Float(detail / 2) * sin(phi))
            if step > 0, step < 1 {
                let count = Int((end - start) / step)
                guard count > 0 else { continue }
                step = (end - start) / Float(count)
                for column in 0...count {
                    angles.append([phi, start + Float(column) * step + (offsetsRows && row % 2 > 0 ? step / 2 : 0)])
                }
            } else if !skipsPoles {
                angles.append([phi, step < 0 ? 0 : .pi / 2])
            }
        }
    }

    /// Turns a drawable so that its front faces away from the center of the sphere that the point is on.
    public func turnOutward(_ drawable: HDrawable, at index: Int) {
        let layer = index / pointsPerLayer
        let direction = (point(at: index) - sphere(layer).center).normalized
        // First tilt it up or down, and then turn it around an axis that was upright before that.
        func angle(_ x: Float, _ y: Float) -> Float { atan2(y, x) }
        let flat = Swift.max(1 - direction.y * direction.y, 0).squareRoot()
        let tilt = -angle(flat, direction.y)
        let around = direction.x == 0 && direction.z == 0 ? 0 : angle(direction.z, direction.x)
        drawable.rotation.x = tilt * 180 / .pi
        drawable.axisRotation = HAxisRotation(
            degrees: around * 180 / .pi, axis: [0, sin(tilt + .pi / 2), cos(tilt + .pi / 2)]
        )
    }
}
