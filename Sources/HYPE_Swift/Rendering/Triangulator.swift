import CoreGraphics
import simd

/// Divides shapes into triangles.
enum Triangulator {
    private typealias Point = SIMD2<Double>

    /// Fills everything the contours go around, with holes where they cancel out (the
    /// "nonzero" rule). Returns three points for each triangle.
    static func triangulate(_ contours: [[SIMD2<Float>]]) -> [SIMD2<Float>] {
        let contours = contours.map { $0.map { Point($0) } }.filter { $0.count > 2 }
        var result: [Point] = []
        if contours.count == 1, isSimple(contours[0]) {
            result = clipEars(contours[0])
        } else if !contours.isEmpty {
            for (outside, holes) in resolve(contours) {
                result += clipEars(connect(outside, with: holes))
            }
        }
        return result.map { SIMD2<Float>($0) }
    }

    private static func cross(_ a: Point, _ b: Point, _ c: Point) -> Double {
        (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
    }

    private static func area(_ points: [Point]) -> Double {
        var sum = 0.0
        var previous = points[points.count - 1]
        for point in points {
            sum += previous.x * point.y - point.x * previous.y
            previous = point
        }
        return sum / 2
    }

    private static func isSimple(_ points: [Point]) -> Bool {
        let n = points.count
        if n == 3 { return true }
        for i in 0..<n {
            let (a, b) = (points[i], points[(i + 1) % n])
            guard i + 2 < n else { break }
            for j in (i + 2)..<n where !(i == 0 && j == n - 1) {
                let (c, d) = (points[j], points[(j + 1) % n])
                let (d1, d2) = (cross(a, b, c), cross(a, b, d))
                let (d3, d4) = (cross(c, d, a), cross(c, d, b))
                if d1 * d2 <= 0, d3 * d4 <= 0,
                   max(a.x, b.x) >= min(c.x, d.x), max(c.x, d.x) >= min(a.x, b.x),
                   max(a.y, b.y) >= min(c.y, d.y), max(c.y, d.y) >= min(a.y, b.y) { return false }
            }
        }
        return true
    }

    /// Untangles contours that cross themselves or each other into separate shapes, each with its holes.
    private static func resolve(_ contours: [[Point]]) -> [(outside: [Point], holes: [[Point]])] {
        // Core Graphics works with a fixed precision, so give it numbers of a decent size.
        let extent = contours.joined().reduce(0.0) { max($0, abs($1.x), abs($1.y)) }
        guard extent > 0 else { return [] }
        let scale = 1000 / extent
        let path = CGMutablePath()
        for contour in contours {
            path.addLines(between: contour.map { CGPoint(x: $0.x * scale, y: $0.y * scale) })
            path.closeSubpath()
        }
        return path.normalized(using: .winding).componentsSeparated(using: .winding).compactMap { component in
            var parts = HOutline(cgPath: component, curveDetail: 8).contours
                .map { $0.points.map { Point($0) / scale } }
                .filter { $0.count > 2 }
            guard let largest = parts.indices.max(by: { abs(area(parts[$0])) < abs(area(parts[$1])) }) else { return nil }
            let outside = parts.remove(at: largest)
            return (outside, parts)
        }
    }

    /// Joins holes to the outside with cuts, which leaves a single contour.
    private static func connect(_ outside: [Point], with holes: [[Point]]) -> [Point] {
        var result = area(outside) > 0 ? outside : outside.reversed()
        // From left to right, so that every hole can be reached from what is already connected.
        let holes = holes
            .map { area($0) < 0 ? $0 : $0.reversed() }
            .map { hole -> [Point] in
                let first = hole.indices.min { (hole[$0].x, hole[$0].y) < (hole[$1].x, hole[$1].y) }!
                return Array(hole[first...] + hole[..<first])
            }
            .sorted { $0[0].x < $1[0].x }
        for hole in holes {
            let bridge = findBridge(from: hole[0], in: result)
            result.insert(contentsOf: hole + [hole[0], result[bridge]], at: bridge + 1)
        }
        return result
    }

    /// Finds a point of the polygon that can be connected to `point`, to its left, without crossing an edge.
    private static func findBridge(from point: Point, in polygon: [Point]) -> Int {
        var best: Int?
        var edgeX = -Double.infinity
        for i in polygon.indices {
            let next = (i + 1) % polygon.count
            let (a, b) = (polygon[i], polygon[next])
            guard min(a.y, b.y) <= point.y, point.y <= max(a.y, b.y), a.y != b.y else { continue }
            let x = a.x + (point.y - a.y) * (b.x - a.x) / (b.y - a.y)
            if x <= point.x, x > edgeX {
                edgeX = x
                best = a.x < b.x ? i : next
            }
        }
        guard let candidate = best else {
            return polygon.indices.min { simd_distance_squared(polygon[$0], point) < simd_distance_squared(polygon[$1], point) }!
        }
        // Corners inside the triangle between the point, the edge and the candidate are in the
        // way. Of those, the one at the smallest angle from the horizontal can be seen.
        let m = polygon[candidate]
        let hit = Point(edgeX, point.y)
        var result = candidate
        var smallest = Double.infinity
        for i in polygon.indices where polygon[i].x <= point.x && polygon[i].x >= min(m.x, edgeX) && polygon[i] != point {
            let p = polygon[i]
            let (d1, d2, d3) = (cross(point, hit, p), cross(hit, m, p), cross(m, point, p))
            let isInside = (d1 >= 0 && d2 >= 0 && d3 >= 0) || (d1 <= 0 && d2 <= 0 && d3 <= 0)
            guard isInside else { continue }
            let angle = abs(point.y - p.y) / max(point.x - p.x, 1e-12)
            let isOpen = isInsideCorner(point, at: i, of: polygon)
            if isOpen, angle < smallest || (angle == smallest && p.x > polygon[result].x) {
                smallest = angle
                result = i
            }
        }
        return result
    }

    /// Whether the direction from a corner to `point` starts out inside the polygon.
    private static func isInsideCorner(_ point: Point, at index: Int, of polygon: [Point]) -> Bool {
        let n = polygon.count
        let (before, corner, after) = (polygon[(index + n - 1) % n], polygon[index], polygon[(index + 1) % n])
        return cross(before, corner, after) >= 0
            ? cross(corner, after, point) >= 0 && cross(before, corner, point) >= 0
            : !(cross(corner, after, point) < 0 && cross(before, corner, point) < 0)
    }

    /// Cuts off one corner after the other.
    private static func clipEars(_ polygon: [Point]) -> [Point] {
        var points = area(polygon) >= 0 ? polygon : polygon.reversed()
        var result: [Point] = []
        result.reserveCapacity(points.count * 3)
        var i = 0
        var misses = 0
        while points.count > 3 {
            let n = points.count
            i %= n
            let (a, b, c) = (points[(i + n - 1) % n], points[i], points[(i + 1) % n])
            let turn = cross(a, b, c)
            if turn == 0 || (turn > 0 && !hasPoint(points, in: a, b, c)) || misses > n {
                // With rounding errors there may be no perfect ear; then settle for any corner.
                if turn > 0 { result += [a, b, c] }
                points.remove(at: i)
                misses = 0
                // Skipping a corner after a cut avoids long slivers.
                i += turn == 0 ? 0 : 1
            } else {
                i += 1
                misses += 1
            }
        }
        if points.count == 3, cross(points[0], points[1], points[2]) > 0 { result += points }
        return result
    }

    private static func hasPoint(_ points: [Point], in a: Point, _ b: Point, _ c: Point) -> Bool {
        let (low, high) = (simd_min(a, simd_min(b, c)), simd_max(a, simd_max(b, c)))
        for p in points where p.x >= low.x && p.x <= high.x && p.y >= low.y && p.y <= high.y {
            if p == a || p == b || p == c { continue }
            if cross(a, b, p) >= 0, cross(b, c, p) >= 0, cross(c, a, p) >= 0 { return true }
        }
        return false
    }
}
