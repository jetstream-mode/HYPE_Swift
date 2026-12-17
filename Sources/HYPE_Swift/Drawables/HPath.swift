import Foundation

/// A shape made of lines and curves.
///
/// Its points are stored as fractions of the size, so the shape stretches with ``HDrawable/width``
/// and ``HDrawable/height``. There are ready-made ones, such as ``star(points:depth:angle:)``.
public final class HPath: HDrawable {
    public enum Mode: Sendable {
        /// The outline runs from the first point to the last.
        case open
        /// The outline returns to the first point.
        case closed
        /// Only the points themselves are drawn, with the stroke.
        case points
    }

    /// A point of a path, and how the line from the previous one gets there.
    public struct Vertex: Hashable, Sendable {
        /// The place, as a fraction of the size of the path.
        public var point: SIMD2<Float>
        /// None for a straight line, one for a quadratic curve, or two for a cubic one. Also fractions.
        public var controls: [SIMD2<Float>]

        public init(_ point: SIMD2<Float>, controls: [SIMD2<Float>] = []) {
            self.point = point
            self.controls = controls
        }
    }

    /// The directions a triangle can point in.
    public enum Direction: Sendable {
        case up, down, left, right
        case topLeft, topRight, bottomLeft, bottomRight
    }

    public enum TriangleKind: Sendable {
        /// Two equal sides, as wide and high as you make it.
        case isosceles
        /// Three equal sides.
        case equilateral
        /// One angle of 90 degrees.
        case right
    }

    public var mode: Mode { didSet { shape = nil } }
    public var vertices: [Vertex] = [] { didSet { shape = nil } }
    /// An image to fill the path with. There is no stroke then.
    public var texture: HTexture?
    /// Gives every vertex its own color, blending in between. See ``HColorist/parts`` for what it colors.
    public var vertexColorist: (any HColorist)? { didSet { poolColors = [] } }
    /// Shows the control points of curves.
    public var showsHandles = false

    private struct Shape {
        var outline: HOutline
        /// For each point of the outline, the vertex that gives it its color.
        var owners: [Int]
    }
    private var shape: Shape?
    private var poolColors: [HColor] = []

    public init(_ mode: Mode = .open, vertices: [Vertex] = []) {
        self.mode = mode
        self.vertices = vertices
        super.init()
    }

    // MARK: Ready-made shapes

    /// A line between two points. Its size and position follow from them.
    public static func line(from start: SIMD2<Float>, to end: SIMD2<Float>) -> HPath {
        let path = HPath()
        path.addPoint(x: start.x, y: start.y)
        path.addPoint(x: end.x, y: end.y)
        path.fitToVertices()
        return path
    }

    public static func triangle(_ kind: TriangleKind = .isosceles, pointing direction: Direction = .up) -> HPath {
        let points: [SIMD2<Float>]
        switch direction {
        case .up: points = [[0.5, 0], [0, 1], [1, 1]]
        case .down: points = [[0.5, 1], [1, 0], [0, 0]]
        case .right: points = [[1, 0.5], [0, 0], [0, 1]]
        case .left: points = [[0, 0.5], [1, 1], [1, 0]]
        case .topLeft: points = [[0, 0], [0, 1], [1, 0]]
        case .topRight: points = [[1, 0], [0, 0], [1, 1]]
        case .bottomRight: points = [[1, 1], [0, 1], [1, 0]]
        case .bottomLeft: points = [[0, 1], [0, 0], [1, 1]]
        }
        let path = HPath(.closed, vertices: points.map { Vertex($0) })
        let ratio: Float
        switch kind {
        case .isosceles: return path
        case .equilateral: ratio = sin(2 * .pi / 6)
        case .right: ratio = 0.5
        }
        switch direction {
        case .up, .down: path.height = path.width * ratio
        case .left, .right: path.width = path.height * ratio
        default: return path
        }
        path.isProportional = true
        return path
    }

    /// A shape with equal sides. The first corner is on the right, turned clockwise by `angle` degrees.
    public static func polygon(sides: Int, angle: Float = 0) -> HPath {
        let path = HPath(.closed)
        path.setPolygon(sides: sides, angle: angle)
        return path
    }

    /// A star. `depth` is how far it is cut in: 0 makes a polygon, and 1 goes all the way to the center.
    public static func star(points: Int, depth: Float, angle: Float = 0) -> HPath {
        let path = HPath(.closed)
        path.setStar(points: points, depth: depth, angle: angle)
        return path
    }

    /// Turns this path into a polygon, keeping its size.
    public func setPolygon(sides: Int, angle: Float = 0) {
        mode = .closed
        let step = 2 * Float.pi / Float(max(sides, 1))
        vertices = (0..<max(sides, 0)).map { Vertex(Self.onCircle(angle * .pi / 180 + step * Float($0), radius: 0.5)) }
    }

    /// Turns this path into a star, keeping its size.
    public func setStar(points: Int, depth: Float, angle: Float = 0) {
        mode = .closed
        let step = 2 * Float.pi / Float(max(points, 1))
        vertices = (0..<max(points, 0)).flatMap { index in
            let radians = angle * .pi / 180 + step * Float(index)
            return [
                Vertex(Self.onCircle(radians, radius: 0.5)),
                Vertex(Self.onCircle(radians + step / 2, radius: (1 - depth) / 2))
            ]
        }
    }

    private static func onCircle(_ radians: Float, radius: Float) -> SIMD2<Float> {
        [0.5 + radius * cos(radians), 0.5 + radius * sin(radians)]
    }

    // MARK: Building

    private func fraction(_ point: SIMD2<Float>) -> SIMD2<Float> {
        point / SIMD2(width == 0 ? 100 : width, height == 0 ? 100 : height)
    }

    /// Adds a point, in stage units from the top left corner of the path.
    public func addPoint(x: Float, y: Float) {
        vertices.append(Vertex(fraction([x, y])))
    }

    /// Adds a quadratic curve to a point, in stage units.
    public func addCurve(control: SIMD2<Float>, to point: SIMD2<Float>) {
        vertices.append(Vertex(fraction(point), controls: [fraction(control)]))
    }

    /// Adds a cubic curve to a point, in stage units.
    public func addCurve(control1: SIMD2<Float>, control2: SIMD2<Float>, to point: SIMD2<Float>) {
        vertices.append(Vertex(fraction(point), controls: [fraction(control1), fraction(control2)]))
    }

    /// Makes the size fit the vertices, with the anchor at the point that was (0, 0). What you see stays the same.
    public func fitToVertices() {
        var (low, high) = (SIMD2<Float>.zero, SIMD2<Float>.zero)
        for point in vertices.flatMap({ [$0.point] + $0.controls }) {
            low.clamp(lowerBound: SIMD2(repeating: -.infinity), upperBound: point)
            high.clamp(lowerBound: point, upperBound: SIMD2(repeating: .infinity))
        }
        let extent = high - low
        func adjusted(_ point: SIMD2<Float>) -> SIMD2<Float> {
            [extent.x == 0 ? 0 : (point.x - low.x) / extent.x, extent.y == 0 ? 0 : (point.y - low.y) / extent.y]
        }
        vertices = vertices.map { Vertex(adjusted($0.point), controls: $0.controls.map(adjusted)) }
        let zero = adjusted(.zero)
        anchor = HAnchor(u: zero.x, v: zero.y, w: anchor.w)
        let wasProportional = isProportional
        isProportional = false
        resize(width: width * extent.x, height: height * extent.y)
        isProportional = wasProportional
    }

    public override func copy() -> HPath {
        let copy = HPath(mode, vertices: vertices)
        copy.copyProperties(from: self)
        copy.texture = texture
        copy.vertexColorist = vertexColorist
        copy.poolColors = poolColors
        copy.showsHandles = showsHandles
        // Sharing the outline lets copies be drawn together.
        copy.shape = currentShape
        return copy
    }

    private var currentShape: Shape {
        if let shape { return shape }
        var points: [SIMD2<Float>] = []
        var owners: [Int] = []
        func add(_ point: SIMD2<Float>, _ owner: Int) {
            guard points.last != point else { return }
            points.append(point)
            owners.append(owner)
        }
        // The first vertex has nothing before it to curve from, unless the path is closed.
        let isClosed = mode == .closed
        for (index, vertex) in vertices.enumerated() {
            if index == 0 {
                add(vertex.point, 0)
                continue
            }
            addSegment(from: vertices[index - 1], to: vertex, owner: index, add: add)
        }
        if isClosed, let first = vertices.first, let last = vertices.last, !first.controls.isEmpty {
            addSegment(from: last, to: first, owner: 0, add: add)
        }
        let result = Shape(
            outline: HOutline(points: points, isClosed: isClosed && vertices.count > 2), owners: owners
        )
        shape = result
        return result
    }

    private func addSegment(from start: Vertex, to end: Vertex, owner: Int, add: (SIMD2<Float>, Int) -> Void) {
        switch end.controls.count {
        case 0:
            add(end.point, owner)
        case 1:
            for point in HMath.quadraticCurve(from: start.point, end.controls[0], to: end.point, steps: 20) { add(point, owner) }
        default:
            for point in HMath.cubicCurve(
                from: start.point, end.controls[0], end.controls[1], to: end.point, steps: 20
            ) { add(point, owner) }
        }
    }

    // MARK: Hit testing

    public override func containsLocal(x: Float, y: Float) -> Bool {
        guard width != 0, height != 0, !vertices.isEmpty else { return false }
        let point = SIMD2(x / width, y / height)
        switch mode {
        case .points:
            return vertices.contains { $0.point == point }
        case .open where fill == nil:
            // Without a fill there is only the line, and a little around it.
            let size = SIMD2(width, height)
            let points = currentShape.outline.contours.first?.points ?? []
            return zip(points, points.dropFirst()).contains { Self.distance(from: [x, y], to: $0 * size, $1 * size) <= 1.5 }
        default:
            return currentShape.outline.contains(point)
        }
    }

    private static func distance(from point: SIMD2<Float>, to a: SIMD2<Float>, _ b: SIMD2<Float>) -> Float {
        let (line, offset) = (b - a, point - a)
        let lengthSquared = (line * line).sum()
        let t = lengthSquared == 0 ? 0 : min(max((line * offset).sum() / lengthSquared, 0), 1)
        let rest = offset - line * t
        return (rest * rest).sum().squareRoot()
    }

    // MARK: Drawing

    private func vertexColors() -> [HColor]? {
        guard let vertexColorist else { return nil }
        if vertexColorist is HColorPool {
            // Picked once, or they would flicker.
            while poolColors.count < vertices.count {
                poolColors.append(vertexColorist.color(at: position, base: fill ?? .white) ?? .white)
            }
            return Array(poolColors.prefix(vertices.count))
        }
        return vertices.map { vertex in
            let offset = vertex.point * SIMD2(width, height) - anchorOffset
            let base = fill ?? .white
            return (vertexColorist.color(at: position + [offset.x, offset.y, 0], base: base) ?? base).opacity(base.alpha)
        }
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        guard !vertices.isEmpty else { return }
        let size = HVector(width, height, 1)
        let origin = HVector(-anchorOffset.x, -anchorOffset.y, 0)
        if mode == .points {
            guard let stroke else { return }
            for vertex in vertices {
                let center = HVector(vertex.point.x, vertex.point.y, 0) * size + origin
                g.ellipse(center: center, width: stroke.width, height: stroke.width, fill: stroke.color, stroke: nil, opacity: opacity)
            }
            return
        }

        let shape = currentShape
        let colors = vertexColors()
        g.push()
        g.translate(origin)
        g.scale(size)
        if let fill {
            if let colors, vertexColorist?.parts.contains(.fill) == true {
                let geometry = HGeometry(shape.outline.triangles.map { point in
                    MeshVertex([point.x, point.y, 0], uv: point, color: color(of: point, in: shape, from: colors).premultiplied())
                })
                g.draw(geometry, color: .white, opacity: opacity, texture: texture)
            } else {
                g.draw(shape.outline.fillGeometry, color: fill, opacity: opacity, texture: texture)
            }
        }
        g.pop()

        if texture == nil, let stroke {
            if let colors, vertexColorist?.parts.contains(.stroke) == true {
                let points = shape.outline.contours.first?.points ?? []
                for i in points.indices where i + 1 < points.count || shape.outline.contours[0].isClosed {
                    let (a, b) = (points[i], points[(i + 1) % points.count])
                    let mixed = (color(of: a, in: shape, from: colors).vector + color(of: b, in: shape, from: colors).vector) / 2
                    g.line(
                        from: HVector(a.x, a.y, 0) * size + origin, to: HVector(b.x, b.y, 0) * size + origin,
                        stroke: HStroke(HColor(vector: mixed), width: stroke.width), opacity: opacity
                    )
                }
            } else {
                g.strokeOutline(shape.outline, stroke: stroke, opacity: opacity, scaledBy: size, offset: origin)
            }
        }
        if showsHandles { drawHandles(in: g, opacity: opacity) }
    }

    /// The color at a corner of one of the triangles, which is a point of the outline or where it crosses itself.
    private func color(of point: SIMD2<Float>, in shape: Shape, from colors: [HColor]) -> HColor {
        let points = shape.outline.contours.first?.points ?? []
        var (best, smallest) = (0, Float.infinity)
        for (index, other) in points.enumerated() {
            let offset = other - point
            let distance = (offset * offset).sum()
            if distance < smallest { (best, smallest) = (index, distance) }
        }
        return colors[shape.owners[min(best, shape.owners.count - 1)]]
    }

    private func drawHandles(in g: HGraphics, opacity: Float) {
        let lineStroke = HStroke(HColor(hex: 0x999999, alpha: 0.5), width: 2)
        func place(_ point: SIMD2<Float>) -> HVector {
            [point.x * width - anchorOffset.x, point.y * height - anchorOffset.y, 0]
        }
        func handle(_ point: SIMD2<Float>) {
            let depthMode = g.depthMode
            g.depthMode = .drawingOrder
            g.ellipse(center: place(point), width: 8, height: 8, fill: HColor(hex: 0xFF3300), stroke: lineStroke, opacity: opacity)
            g.depthMode = depthMode
        }
        let isClosed = mode == .closed && vertices.count > 2
        for index in (isClosed ? 0 : 1)..<max(vertices.count, 1) where !vertices[index].controls.isEmpty {
            let (previous, vertex) = (vertices[(index + vertices.count - 1) % vertices.count], vertices[index])
            let (first, last) = (vertex.controls[0], vertex.controls[min(1, vertex.controls.count - 1)])
            g.line(from: place(previous.point), to: place(first), stroke: lineStroke, opacity: opacity)
            g.line(from: place(vertex.point), to: place(last), stroke: lineStroke, opacity: opacity)
            if vertex.controls.count > 1 { g.line(from: place(first), to: place(last), stroke: lineStroke, opacity: opacity) }
            handle(first)
            if vertex.controls.count > 1 { handle(last) }
        }
    }
}
