import CoreGraphics
import simd

/// A flat shape made of one or more lines, straight or curved, for ``HGraphics/path(_:fill:stroke:opacity:)``.
///
/// What its lines go around is filled. A contour that runs the other way around
/// inside another one makes a hole.
public final class HOutline {
    /// One line of the shape.
    public struct Contour: Hashable, Sendable {
        public var points: [SIMD2<Float>]
        /// Whether the outline connects the last point to the first. The fill always does.
        public var isClosed: Bool

        public init(points: [SIMD2<Float>], isClosed: Bool = true) {
            self.points = points
            self.isClosed = isClosed
        }
    }

    public let contours: [Contour]

    public init(contours: [Contour]) {
        // Points on top of each other have no direction, which outlines need.
        self.contours = contours.compactMap { contour in
            var points: [SIMD2<Float>] = []
            for point in contour.points where points.last != point { points.append(point) }
            if contour.isClosed, points.count > 1, points.first == points.last { points.removeLast() }
            return points.isEmpty ? nil : Contour(points: points, isClosed: contour.isClosed)
        }
    }

    public convenience init(points: [SIMD2<Float>], isClosed: Bool = true) {
        self.init(contours: [Contour(points: points, isClosed: isClosed)])
    }

    /// Creates a shape from a `CGPath`. Curves are divided into `curveDetail` lines each.
    public convenience init(cgPath: CGPath, curveDetail: Int = 20) {
        self.init(contours: Self.contours(of: cgPath, curveDetail: curveDetail))
    }

    /// The triangles that fill the shape.
    lazy var triangles: [SIMD2<Float>] = Triangulator.triangulate(contours.map(\.points))

    lazy var fillGeometry = HGeometry(triangles.map { MeshVertex([$0.x, $0.y, 0], uv: $0) })

    /// Whether a point is inside the filled shape.
    public func contains(_ point: SIMD2<Float>) -> Bool {
        var winding = 0
        for contour in contours {
            let points = contour.points
            for i in points.indices {
                let (a, b) = (points[i], points[(i + 1) % points.count])
                let side = (b.x - a.x) * (point.y - a.y) - (point.x - a.x) * (b.y - a.y)
                if a.y <= point.y {
                    if b.y > point.y, side > 0 { winding += 1 }
                } else if b.y <= point.y, side < 0 {
                    winding -= 1
                }
            }
        }
        return winding != 0
    }

    static func contours(of path: CGPath, curveDetail: Int) -> [Contour] {
        var contours: [Contour] = []
        var current = Contour(points: [], isClosed: false)
        func finish() {
            if current.points.count > 1 { contours.append(current) }
        }
        path.applyWithBlock { element in
            let p = element.pointee.points
            func point(_ i: Int) -> SIMD2<Float> { SIMD2(Float(p[i].x), Float(p[i].y)) }
            switch element.pointee.type {
            case .moveToPoint:
                finish()
                current = Contour(points: [point(0)], isClosed: false)
            case .addLineToPoint:
                current.points.append(point(0))
            case .addQuadCurveToPoint:
                current.points += HMath.quadraticCurve(from: current.points.last ?? point(0), point(0), to: point(1), steps: curveDetail)
            case .addCurveToPoint:
                current.points += HMath.cubicCurve(
                    from: current.points.last ?? point(0), point(0), point(1), to: point(2), steps: curveDetail
                )
            case .closeSubpath:
                current.isClosed = true
                let start = current.points.first
                finish()
                current = Contour(points: start.map { [$0] } ?? [], isClosed: false)
            @unknown default:
                break
            }
        }
        finish()
        return contours
    }
}
