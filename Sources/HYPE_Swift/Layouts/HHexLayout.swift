/// The centers of a honeycomb, ring by ring from the middle.
public struct HHexLayout: HIndexedLayout, Sendable {
    public var center: HVector
    /// The length of the sides of the cells.
    public var spacing: Float
    public var currentIndex = 0

    public init(center: HVector = .zero, spacing: Float) {
        self.center = center
        self.spacing = spacing
    }

    /// The ring a point is on. The one in the middle is on ring 0, and ring `n` has `6 * n` points.
    public func ring(at index: Int) -> Int {
        var ring = 0
        while 3 * ring * (ring + 1) < index { ring += 1 }
        return ring
    }

    public func point(at index: Int) -> HVector {
        let ring = ring(at: index)
        var cell = SIMD2<Float>.zero
        if ring > 0 {
            let directions: [SIMD2<Float>] = [[1, 0], [0, 1], [-1, 1], [-1, 0], [0, -1], [1, -1]]
            let place = index - 1 - 3 * ring * (ring - 1)
            cell = [0, -Float(ring)]
            for side in 0..<(place / ring) { cell += directions[side] * Float(ring) }
            cell += directions[place / ring] * Float(place % ring + 1)
        }
        return [
            spacing * 1.5 * cell.x + center.x,
            spacing * Float(3).squareRoot() * (cell.y + cell.x / 2) + center.y,
            center.z
        ]
    }
}
