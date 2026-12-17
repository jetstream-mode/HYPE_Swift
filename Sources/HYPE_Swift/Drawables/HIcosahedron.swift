/// A solid with 20 equal triangles as its sides.
public final class HIcosahedron: HDrawable3D {
    public override init(width: Float = 100, height: Float = 100, depth: Float = 100) {
        super.init(width: width, height: height, depth: depth)
    }

    public convenience init(size: Float) {
        self.init(width: size, height: size, depth: size)
    }

    private static let corners: [HVector] = {
        let t: Float = 1.61803399 / 2  // half the golden ratio
        return [
            [-0.5, t, 0], [0.5, t, 0], [-0.5, -t, 0], [0.5, -t, 0],
            [0, -0.5, t], [0, 0.5, t], [0, -0.5, -t], [0, 0.5, -t],
            [t, 0, -0.5], [t, 0, 0.5], [-t, 0, -0.5], [-t, 0, 0.5]
        ]
    }()

    private static let triangles: [SIMD3<Int>] = [
        [0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11],
        [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
        [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
        [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]
    ]

    private static func makeGeometry() -> HGeometry {
        HGeometry(triangles.flatMap { triangle in
            let points = [corners[triangle.x], corners[triangle.y], corners[triangle.z]]
            let outward = (points[0] + points[1] + points[2]).normalized
            return points.map { MeshVertex($0, normal: outward) }
        })
    }

    private static let edges = triangles.flatMap { [($0.x, $0.y), ($0.y, $0.z), ($0.z, $0.x)] }.filter { $0.0 < $0.1 }

    /// Copies share their geometry, which lets them be drawn together.
    private var geometry = makeGeometry()

    public override func copy() -> HIcosahedron {
        let copy = HIcosahedron()
        copy.copy3DProperties(from: self)
        copy.geometry = geometry
        return copy
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        let size = HVector(width, height, depth)
        if let fill {
            g.push()
            g.translate(centerOffset)
            g.scale(size)
            g.draw(geometry, color: fill, opacity: opacity, isSolid: true)
            g.pop()
        }
        if let stroke {
            for (a, b) in Self.edges {
                g.line(
                    from: centerOffset + Self.corners[a] * size, to: centerOffset + Self.corners[b] * size,
                    stroke: stroke, opacity: opacity
                )
            }
        }
    }
}
