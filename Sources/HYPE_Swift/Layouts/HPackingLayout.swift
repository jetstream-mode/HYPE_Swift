/// Circles of all sizes that fill an area without touching, the largest first.
///
/// They are placed at random when you create the layout. It ends after the last circle.
public struct HPackingLayout: HLayout, Sendable {
    public struct Circle: Hashable, Sendable {
        public var center: HVector
        public var diameter: Float
    }

    public let circles: [Circle]
    public var currentIndex = 0

    /// Fills an area.
    /// - Parameters:
    ///   - origin: The top left corner of the area.
    ///   - count: The number of circles to aim for. There may be fewer if they do not fit.
    ///   - attempts: How often to look for a free spot before trying a smaller size.
    public init(
        width: Float, height: Float, origin: HVector = .zero, count: Int = 100, attempts: Int = 200,
        minimumSize: Float = 3, maximumSize: Float = 450
    ) {
        var circles: [Circle] = []
        var size = maximumSize
        var space = width * height
        for _ in 0..<count where circles.count < count && size >= minimumSize {
            let start = circles.count
            for _ in 0..<attempts {
                guard circles.count < count, size >= minimumSize else { break }
                let center = HVector(.random(in: 0...Swift.max(width, 0)), .random(in: 0...Swift.max(height, 0)), 0)
                let radius = size / 2
                let isFree = circles.allSatisfy {
                    let distance = $0.diameter / 2 + radius
                    let offset = $0.center - center
                    return distance * distance <= offset.x * offset.x + offset.y * offset.y
                }
                guard isFree else { continue }
                circles.append(Circle(center: center, diameter: size))
                let area = Float.pi * radius * radius * 0.8
                space -= area
                // Once there is no room for 20 more of this size, go smaller.
                if space / area < 20 { size *= 0.95 }
            }
            if circles.count == start { size *= 0.95 }
        }
        self.circles = circles.map { Circle(center: $0.center + origin, diameter: $0.diameter) }
    }

    public mutating func next() -> HVector? {
        defer { currentIndex += 1 }
        return circles.indices.contains(currentIndex) ? circles[currentIndex].center : nil
    }
}
