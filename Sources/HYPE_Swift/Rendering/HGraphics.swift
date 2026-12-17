import CoreGraphics
import Foundation
import simd

/// The drawing surface of a sketch, ``HSketch/g``.
///
/// It works like Processing's P3D renderer: shapes are drawn in call order on
/// a stage with y pointing down, seen through a perspective camera that shows
/// z = 0 at actual size. Something nearer covers something further away; at
/// equal depth, the later one wins.
public final class HGraphics {
    /// How shapes cover each other.
    public enum DepthMode: Sendable {
        /// What is nearer covers what is further away. This is the default.
        case nearest
        /// What is drawn later covers what is drawn earlier, wherever it is.
        case drawingOrder
        /// Triangles are drawn from back to front, which is what see-through
        /// shapes need. Outlines end up on top.
        case sorted
    }

    /// The stage size.
    public private(set) var width: Float = 0
    public private(set) var height: Float = 0

    /// How shapes drawn from now on cover each other. It is `.nearest` at the start of a frame.
    public var depthMode = DepthMode.nearest {
        didSet {
            if oldValue == .sorted { flushSorted() }
            if depthMode == .sorted { sortedFirstBatch = batches.count }
        }
    }

    /// How finely ``sphere(center:radius:fill:stroke:opacity:)`` is divided, unless told otherwise.
    public var sphereDetail = 30

    private(set) var transform = matrix_identity_float4x4
    private var transformStack: [simd_float4x4] = []
    private var isOrthographic = false
    private var lightFalloff = SIMD4<Float>(1, 0, 0, 0)
    private var lightIndex = 0

    // What was drawn this frame, read by HRenderer.
    private(set) var backgroundColor = HColor.clear
    private(set) var batches: [Batch] = []
    private(set) var rects: [RectInstance] = []
    private(set) var meshes: [MeshInstance] = []
    private(set) var lines: [LineInstance] = []
    private(set) var joins: [JoinInstance] = []
    private(set) var looseVertices: [MeshVertex] = []
    private(set) var lightSets: [LightSet] = [LightSet()]

    private var sorted: [SortedPiece] = []
    private var sortedVertices: [MeshVertex] = []

    /// Called with a picture of the finished frame.
    private(set) var captureHandlers: [(CGImage) -> Void] = []

    private static let unitSquare = HGeometry.makeUnitSquare()
    private static let cubeSides = HGeometry.makeCubeSides()
    private static let cube = HGeometry(cubeSides.flatMap(\.vertices))
    private static let identity = MeshInstance(
        transform: matrix_identity_float4x4, color: SIMD4(repeating: 1), options: [0, 1, 0, 0]
    )
    private var spheres: [Int: (geometry: HGeometry, edges: [(HVector, HVector)])] = [:]

    init() {}

    // MARK: Stage

    /// Fills the whole view with a color, covering everything drawn so far this frame.
    public func background(_ color: HColor) {
        backgroundColor = color
        removeAllDrawing()
    }

    /// Asks for a picture of this frame. It is handed over once the frame is complete.
    public func capture(_ handler: @escaping (CGImage) -> Void) {
        captureHandlers.append(handler)
    }

    // MARK: Lights

    /// Lights everything drawn after this call, until the end of the frame:
    /// half ambient light, half light shining from the viewer into the stage.
    public func lights() {
        let falloff = lightFalloff
        lightFalloff = [1, 0, 0, 0]
        ambientLight(HColor(gray: 128 / 255))
        changeLights { $0.add(Light(position: [0, 0, 1, 0], color: SIMD4(repeating: 128 / 255), falloff: [1, 0, 0, 0])) }
        lightFalloff = falloff
    }

    /// Turns the lights off for everything drawn after this call.
    public func noLights() {
        guard lightIndex != 0 else { return }
        flushSorted()
        lightIndex = 0
    }

    /// Adds light that reaches everything equally.
    public func ambientLight(_ color: HColor) {
        changeLights { $0.ambient += SIMD4(color.red, color.green, color.blue, 0) }
    }

    /// Adds a light that shines in all directions from a point.
    ///
    /// The position is subject to the current transform. A frame can have up to 8
    /// point and directional lights at a time; more are ignored.
    public func pointLight(_ color: HColor, at position: HVector) {
        var eye = transform * SIMD4(position, 1)
        eye.w = 1
        changeLights { $0.add(Light(position: eye, color: [color.red, color.green, color.blue, 1], falloff: self.lightFalloff)) }
    }

    /// Adds a light that shines in one direction, like the sun.
    public func directionalLight(_ color: HColor, toward direction: HVector) {
        let eye = transform * SIMD4(direction, 0)
        let back = -HVector(eye.x, eye.y, eye.z).normalized
        changeLights { $0.add(Light(position: SIMD4(back, 0), color: [color.red, color.green, color.blue, 1], falloff: [1, 0, 0, 0])) }
    }

    /// Makes point lights added from now on weaker over distance `d`: their
    /// light is divided by `constant + linear * d + quadratic * d * d`.
    public func setLightFalloff(constant: Float = 1, linear: Float = 0, quadratic: Float = 0) {
        lightFalloff = [constant, linear, quadratic, 0]
    }

    private func changeLights(_ change: (inout LightSet) -> Void) {
        flushSorted()
        var set = lightSets[lightIndex]
        if lightIndex == 0 { set.ambient = .zero }
        change(&set)
        lightSets.append(set)
        lightIndex = lightSets.count - 1
    }

    // MARK: Camera

    /// Looks at `center` from `eye`, for everything drawn after this call.
    /// This replaces the current transform.
    public func camera(eye: HVector, center: HVector, up: HVector = [0, 1, 0]) {
        let z = (eye - center).normalized
        let x = simd_cross(up, z).normalized
        let y = simd_cross(z, x)
        transform = simd_float4x4(rows: [
            SIMD4(x, -simd_dot(x, eye)), SIMD4(y, -simd_dot(y, eye)), SIMD4(z, -simd_dot(z, eye)), [0, 0, 0, 1]
        ])
    }

    /// Returns to the standard camera, right in front of the center of the stage.
    public func resetCamera() {
        isOrthographic = false
        transform = matrix_identity_float4x4
        translate(HVector(-width / 2, -height / 2, -cameraDistance))
    }

    /// Turns perspective off or on: without it, things keep their size however far away they are.
    public func setPerspective(_ isOn: Bool) {
        flushSorted()
        isOrthographic = !isOn
    }

    /// Where a point ends up on the stage, seen through the camera.
    public func stagePosition(of point: HVector) -> HVector {
        let eye = transform * SIMD4(point, 1)
        let scale = isOrthographic ? 1 : cameraDistance / -eye.z
        return [eye.x * scale + width / 2, eye.y * scale + height / 2, 0]
    }

    // MARK: Transforms

    /// Remembers the current transform until the matching ``pop()``.
    public func push() {
        transformStack.append(transform)
    }

    /// Returns to the transform at the matching ``push()``.
    public func pop() {
        guard let last = transformStack.popLast() else {
            assertionFailure("HGraphics.pop() without a matching push()")
            return
        }
        transform = last
    }

    public func translate(_ offset: HVector) {
        transform.columns.3 = transform * SIMD4(offset, 1)
    }

    public func translate(x: Float = 0, y: Float = 0, z: Float = 0) {
        translate(HVector(x, y, z))
    }

    public func scale(_ factor: Float) {
        scale(HVector(repeating: factor))
    }

    public func scale(_ factors: HVector) {
        transform.columns.0 *= factors.x
        transform.columns.1 *= factors.y
        transform.columns.2 *= factors.z
    }

    public func rotateX(degrees: Float) {
        let (s, c) = Self.sinCos(degrees)
        let (y, z) = (transform.columns.1, transform.columns.2)
        transform.columns.1 = y * c + z * s
        transform.columns.2 = z * c - y * s
    }

    public func rotateY(degrees: Float) {
        let (s, c) = Self.sinCos(degrees)
        let (x, z) = (transform.columns.0, transform.columns.2)
        transform.columns.0 = x * c - z * s
        transform.columns.2 = x * s + z * c
    }

    public func rotateZ(degrees: Float) {
        let (s, c) = Self.sinCos(degrees)
        let (x, y) = (transform.columns.0, transform.columns.1)
        transform.columns.0 = x * c + y * s
        transform.columns.1 = y * c - x * s
    }

    /// Rotates around any axis through the origin.
    public func rotate(degrees: Float, around axis: HVector) {
        let axis = axis.normalized
        guard axis != .zero else { return }
        transform *= simd_float4x4(simd_quatf(angle: degrees * .pi / 180, axis: axis))
    }

    private static func sinCos(_ degrees: Float) -> (Float, Float) {
        let radians = degrees * .pi / 180
        return (sin(radians), cos(radians))
    }

    /// How much the transform enlarges things, on average over the three axes. Outlines grow along.
    private var strokeScale: Float {
        let (a, b, c) = (transform.columns.0, transform.columns.1, transform.columns.2)
        let volume = simd_dot(HVector(a.x, a.y, a.z), simd_cross(HVector(b.x, b.y, b.z), HVector(c.x, c.y, c.z)))
        let size = abs(volume)
        return abs(size - 1) < 1e-4 ? 1 : cbrt(size)
    }

    /// Flat shapes that face the viewer have all their points at exactly the same depth,
    /// so their outline covers their fill by itself. When tilted it needs a little help.
    private var flatStrokePull: Float {
        transform.columns.0.z == 0 && transform.columns.1.z == 0 ? 1 : 0.999
    }

    // MARK: Flat shapes

    public func line(from start: HVector, to end: HVector, stroke: HStroke = HStroke(), opacity: Float = 1) {
        addLine(
            eye(start), eye(end), width: stroke.width * strokeScale,
            color: stroke.color.premultiplied(by: opacity), pull: 0.999
        )
    }

    public func rect(
        x: Float, y: Float, width: Float, height: Float,
        cornerRadii: HRect.CornerRadii = .init(),
        fill: HColor? = .white, stroke: HStroke? = HStroke(), opacity: Float = 1
    ) {
        let half = SIMD2(abs(width), abs(height)) / 2
        let radii = SIMD4(cornerRadii.topLeft, cornerRadii.topRight, cornerRadii.bottomRight, cornerRadii.bottomLeft)
        addRect(
            center: [x + width / 2, y + height / 2], half: half,
            radii: simd_clamp(radii, .zero, SIMD4(repeating: min(half.x, half.y))), isEllipse: false,
            fill: fill, stroke: stroke, opacity: opacity
        )
    }

    /// Draws an ellipse around `center`. `width` and `height` are its full size.
    public func ellipse(
        center: HVector, width: Float, height: Float,
        fill: HColor? = .white, stroke: HStroke? = HStroke(), opacity: Float = 1
    ) {
        push()
        translate(center)
        addRect(
            center: .zero, half: SIMD2(abs(width), abs(height)) / 2, radii: .zero, isEllipse: true,
            fill: fill, stroke: stroke, opacity: opacity
        )
        pop()
    }

    private func addRect(
        center: SIMD2<Float>, half: SIMD2<Float>, radii: SIMD4<Float>, isEllipse: Bool,
        fill: HColor?, stroke: HStroke?, opacity: Float
    ) {
        let stroke = stroke.flatMap { $0.width > 0 ? $0 : nil }
        guard fill != nil || stroke != nil else { return }
        rects.append(RectInstance(
            transform: transform,
            centerAndHalfSize: [center.x, center.y, half.x, half.y],
            radii: radii,
            fill: fill?.premultiplied(by: opacity) ?? .zero,
            stroke: stroke?.color.premultiplied(by: opacity) ?? .zero,
            options: SIMD4((stroke?.width ?? 0) * strokeScale, isEllipse ? 1 : 0, 0, 0)
        ))
        if depthMode == .sorted {
            let depth = (transform * SIMD4(center.x, center.y, 0, 1)).z
            sorted.append(SortedPiece(depth: depth, content: .rect(rects.count - 1)))
        } else {
            addToBatch(.rect, index: rects.count - 1)
        }
    }

    /// Draws a filled shape with any outline, which may bend, have holes and cross itself.
    public func path(
        _ path: HOutline, fill: HColor? = .white, stroke: HStroke? = HStroke(), opacity: Float = 1
    ) {
        if let fill { draw(path.fillGeometry, color: fill, opacity: opacity) }
        if let stroke { strokeOutline(path, stroke: stroke, opacity: opacity) }
    }

    /// Draws an image, or the content of a canvas, stretched to the given size.
    /// The tint colors it: white shows it as it is, and alpha makes it see-through.
    public func image(
        _ texture: HTexture, x: Float, y: Float, width: Float, height: Float,
        tint: HColor = .white, opacity: Float = 1
    ) {
        push()
        translate([x, y, 0])
        scale([width, height, 1])
        draw(Self.unitSquare, color: tint, opacity: opacity, texture: texture)
        pop()
    }

    /// Draws an image at its own size.
    public func image(_ texture: HTexture, x: Float, y: Float, tint: HColor = .white) {
        image(texture, x: x, y: y, width: Float(texture.width), height: Float(texture.height), tint: tint)
    }

    /// Draws a line of text. `x` and `y` are where its baseline starts, or its middle when `isCentered`.
    public func text(
        _ string: String, x: Float, y: Float, size: Float = 16, font: HFont = .system,
        isCentered: Bool = false, fill: HColor = .white, opacity: Float = 1
    ) {
        let line = font.line(string)
        push()
        translate(x: isCentered ? x - line.width * size / 2 : x, y: y)
        scale([size, size, 1])
        for glyph in line.glyphs {
            push()
            translate(x: glyph.x)
            draw(glyph.outline.fillGeometry, color: fill, opacity: opacity)
            pop()
        }
        pop()
    }

    // MARK: Solid shapes

    public func box(
        center: HVector = .zero, width: Float, height: Float, depth: Float,
        textures: HBox.Textures = .init(),
        fill: HColor? = .white, stroke: HStroke? = HStroke(), opacity: Float = 1
    ) {
        if let fill {
            push()
            translate(center)
            scale([width, height, depth])
            if textures.isEmpty {
                draw(Self.cube, color: fill, opacity: opacity)
            } else {
                // The order matters when they are see-through. It is the one of the original.
                for side in [HBox.Side.back, .bottom, .right, .left, .top, .front] {
                    draw(Self.cubeSides[HBox.Side.allCases.firstIndex(of: side)!], color: fill, opacity: opacity, texture: textures[side])
                }
            }
            pop()
        }
        if let stroke {
            let half = HVector(width, height, depth) / 2
            for (a, b) in Self.boxEdges {
                line(from: center + a * half, to: center + b * half, stroke: stroke, opacity: opacity)
            }
        }
    }

    private static let boxEdges: [(HVector, HVector)] = [
        ([-1, -1, -1], [1, -1, -1]), ([-1, 1, -1], [1, 1, -1]), ([-1, -1, 1], [1, -1, 1]), ([-1, 1, 1], [1, 1, 1]),
        ([-1, -1, -1], [-1, 1, -1]), ([1, -1, -1], [1, 1, -1]), ([-1, -1, 1], [-1, 1, 1]), ([1, -1, 1], [1, 1, 1]),
        ([-1, -1, -1], [-1, -1, 1]), ([1, -1, -1], [1, -1, 1]), ([-1, 1, -1], [-1, 1, 1]), ([1, 1, -1], [1, 1, 1])
    ]

    /// Draws a sphere. `detail` is the number of points around it; `nil` means ``sphereDetail``.
    public func sphere(
        center: HVector = .zero, radii: HVector, detail: Int? = nil,
        fill: HColor? = .white, stroke: HStroke? = HStroke(), opacity: Float = 1
    ) {
        let detail = detail ?? sphereDetail
        let sphere = spheres[detail] ?? HGeometry.makeSphere(detail: detail)
        spheres[detail] = sphere
        if let fill {
            push()
            translate(center)
            scale(radii)
            draw(sphere.geometry, color: fill, opacity: opacity, isSolid: true)
            pop()
        }
        if let stroke {
            for (a, b) in sphere.edges {
                line(from: center + a * radii, to: center + b * radii, stroke: stroke, opacity: opacity)
            }
        }
    }

    public func sphere(
        center: HVector = .zero, radius: Float,
        fill: HColor? = .white, stroke: HStroke? = HStroke(), opacity: Float = 1
    ) {
        sphere(center: center, radii: HVector(repeating: radius), fill: fill, stroke: stroke, opacity: opacity)
    }

    /// Draws a strip of triangles: every point after the second makes one with the two before it.
    /// `colors` holds a color for each point; leave it empty to use `fill` for all.
    public func triangleStrip(_ points: [HVector], colors: [HColor] = [], fill: HColor = .white, opacity: Float = 1) {
        guard points.count > 2 else { return }
        let plain = fill.premultiplied(by: opacity)
        let transform = transform
        var places: [HVector] = []
        places.reserveCapacity(points.count)
        var corners: [MeshVertex] = []
        corners.reserveCapacity(points.count)
        for i in points.indices {
            let place = transform * SIMD4(points[i], 1)
            places.append(HVector(place.x, place.y, place.z))
            corners.append(MeshVertex(
                places[i], normal: .zero,
                color: i < colors.count ? colors[i].premultiplied(by: opacity) : plain
            ))
        }
        // Like in Processing, each point has the normal of the last triangle it is in,
        // which makes the light run smoothly along the strip.
        for i in corners.indices {
            let first = min(i, corners.count - 3)
            let normal = simd_cross(places[first + 1] - places[first], places[first + 2] - places[first]).normalized
            // Every other triangle runs the other way around.
            corners[i].normal = SIMD4(first.isMultiple(of: 2) ? normal : -normal, 0)
        }
        if depthMode == .sorted {
            for i in 2..<corners.count {
                addSortedTriangle(Array(corners[(i - 2)...i]), texture: nil, needsPremultiplying: false)
            }
            return
        }
        let start = looseVertices.count
        for i in 2..<corners.count {
            looseVertices.append(corners[i - 2])
            looseVertices.append(corners[i - 1])
            looseVertices.append(corners[i])
        }
        let count = looseVertices.count - start
        if let last = batches.last, last.kind == .mesh, last.geometry == nil, last.state == state, last.texture == nil {
            batches[batches.count - 1].vertexCount += count
        } else {
            meshes.append(Self.identity)
            addToBatch(.mesh, index: meshes.count - 1, vertices: (start, count))
        }
    }

    /// Draws connected lines through the points.
    public func polyline(_ points: [HVector], isClosed: Bool = false, stroke: HStroke = HStroke(), opacity: Float = 1) {
        addPolyline(points.map(eye), isClosed: isClosed, stroke: stroke, opacity: opacity, pull: 0.999)
    }

    // MARK: Recording

    func eye(_ point: HVector) -> HVector {
        let p = transform * SIMD4(point, 1)
        return [p.x, p.y, p.z]
    }

    /// Draws fixed triangles in the current transform. `isSolid` is for closed shapes
    /// whose normals point outward; others are lit as seen from the viewer.
    func draw(
        _ geometry: HGeometry, color: HColor, opacity: Float, texture: HTexture? = nil, isSolid: Bool = false
    ) {
        guard !geometry.vertices.isEmpty else { return }
        let instance = MeshInstance(
            transform: transform, color: color.premultiplied(by: opacity),
            options: [texture == nil ? 0 : 1, isSolid ? 0 : 1, texture?.needsPremultiplying == true ? 1 : 0, 0]
        )
        if depthMode == .sorted {
            sort(geometry, instance, texture: texture)
        } else {
            meshes.append(instance)
            addToBatch(.mesh, index: meshes.count - 1, geometry: geometry, texture: texture)
        }
    }

    func strokeOutline(
        _ path: HOutline, stroke: HStroke, opacity: Float,
        scaledBy factors: HVector = [1, 1, 1], offset: HVector = .zero
    ) {
        for contour in path.contours {
            addPolyline(
                contour.points.map { eye(HVector($0.x, $0.y, 0) * factors + offset) }, isClosed: contour.isClosed,
                stroke: stroke, opacity: opacity, pull: flatStrokePull
            )
        }
    }

    private func addPolyline(_ points: [HVector], isClosed: Bool, stroke: HStroke, opacity: Float, pull: Float) {
        guard stroke.width > 0, points.count > 1 else { return }
        let width = stroke.width * strokeScale
        let color = stroke.color.premultiplied(by: opacity)
        for i in 1..<points.count {
            addLine(points[i - 1], points[i], width: width, color: color, pull: pull)
        }
        if isClosed, points.count > 2 {
            addLine(points[points.count - 1], points[0], width: width, color: color, pull: pull)
        }
        guard width > 1, points.count > 2 else { return }
        for i in (isClosed ? 0 : 1)..<(isClosed ? points.count : points.count - 1) {
            let before = points[(i + points.count - 1) % points.count]
            let after = points[(i + 1) % points.count]
            guard max(before.z, points[i].z, after.z) < nearest else { continue }
            joins.append(JoinInstance(
                before: SIMD4(before, 0), corner: SIMD4(points[i], width), after: SIMD4(after, pull), color: color
            ))
            addToBatch(.join, index: joins.count - 1)
        }
    }

    /// What is nearer to the camera than this is not drawn.
    private var nearest: Float { isOrthographic ? .infinity : -cameraDistance / 10 }

    private func addLine(_ start: HVector, _ end: HVector, width: Float, color: SIMD4<Float>, pull: Float) {
        guard width > 0 else { return }
        var (a, b) = (start, end)
        // Cut off what is behind the camera; it cannot be projected.
        guard a.z < nearest || b.z < nearest else { return }
        if a.z > nearest { a += (b - a) * ((nearest - a.z) / (b.z - a.z)) }
        if b.z > nearest { b += (a - b) * ((nearest - b.z) / (a.z - b.z)) }
        lines.append(LineInstance(start: SIMD4(a, width), end: SIMD4(b, pull), color: color))
        addToBatch(.line, index: lines.count - 1)
    }


    // MARK: Sorting

    private struct SortedPiece {
        enum Content {
            case rect(Int)
            case triangle(firstVertex: Int, texture: HTexture?)
        }
        var depth: Float
        var content: Content
    }

    private func sort(_ geometry: HGeometry, _ instance: MeshInstance, texture: HTexture?) {
        let m = instance.transform
        let corners = geometry.vertices.map { vertex in
            var corner = vertex
            corner.position = m * vertex.position
            corner.color = vertex.color * instance.color
            return corner
        }
        // The cofactors of the transform keep normals right when it scales unevenly.
        let (a, b, c) = (m.columns.0.xyz, m.columns.1.xyz, m.columns.2.xyz)
        let (bc, ca, ab) = (simd_cross(b, c), simd_cross(c, a), simd_cross(a, b))
        let sign: Float = simd_dot(a, bc) < 0 ? -1 : 1
        for i in stride(from: 0, to: corners.count, by: 3) {
            let triangle = corners[i..<i + 3].map { corner in
                var corner = corner
                let n = corner.normal
                corner.normal = SIMD4((bc * n.x + ca * n.y + ab * n.z).normalized * sign, 0)
                return corner
            }
            addSortedTriangle(triangle, texture: texture, needsPremultiplying: instance.options.z > 0)
        }
    }

    private func addSortedTriangle(_ corners: [MeshVertex], texture: HTexture?, needsPremultiplying: Bool) {
        let depth = (corners[0].position.z + corners[1].position.z + corners[2].position.z) / 3
        sorted.append(SortedPiece(depth: depth, content: .triangle(firstVertex: sortedVertices.count, texture: texture)))
        sortedVertices += corners
    }

    /// Draws the shapes that were waiting to be sorted, from back to front, and then their outlines.
    private func flushSorted() {
        defer { sortedFirstBatch = batches.count }
        guard !sorted.isEmpty else { return }
        isFlushing = true
        defer { isFlushing = false }
        let pieces = sorted.enumerated().sorted {
            $0.element.depth == $1.element.depth ? $0.offset < $1.offset : $0.element.depth < $1.element.depth
        }
        let outlines = batches[sortedFirstBatch...]
        batches.removeSubrange(sortedFirstBatch...)
        for (_, piece) in pieces {
            switch piece.content {
            case .rect(let index):
                addToBatch(.rect, index: index)
            case .triangle(let first, let texture):
                let start = looseVertices.count
                looseVertices += sortedVertices[first..<first + 3]
                if let last = batches.last, batches.count > sortedFirstBatch, last.kind == .mesh,
                   last.vertexStart + last.vertexCount == start, last.state == state, last.texture === texture {
                    batches[batches.count - 1].vertexCount += 3
                } else {
                    var instance = Self.identity
                    instance.options.x = texture == nil ? 0 : 1
                    instance.options.z = texture?.needsPremultiplying == true ? 1 : 0
                    meshes.append(instance)
                    addToBatch(.mesh, index: meshes.count - 1, vertices: (start, 3), texture: texture)
                }
            }
        }
        batches += outlines
        sorted.removeAll(keepingCapacity: true)
        sortedVertices.removeAll(keepingCapacity: true)
    }

    /// Batches from here on are the outlines of shapes that wait to be sorted.
    private var sortedFirstBatch = 0
    private var isFlushing = false

    // MARK: Frame

    /// How far the camera is from z = 0: far enough for a 60° view to span the stage height.
    var cameraDistance: Float { height / 2 / tan(.pi / 6) }

    func beginFrame(width: Float, height: Float) {
        self.width = width
        self.height = height
        backgroundColor = .clear
        transformStack.removeAll(keepingCapacity: true)
        resetCamera()
        captureHandlers.removeAll()
        lightSets.removeSubrange(1...)
        lightIndex = 0
        lightFalloff = [1, 0, 0, 0]
        sphereDetail = 30
        removeAllDrawing()
        depthMode = .nearest
    }

    /// Call when all drawing is done, before rendering.
    func endFrame() {
        flushSorted()
    }

    private func removeAllDrawing() {
        batches.removeAll(keepingCapacity: true)
        rects.removeAll(keepingCapacity: true)
        meshes.removeAll(keepingCapacity: true)
        lines.removeAll(keepingCapacity: true)
        joins.removeAll(keepingCapacity: true)
        looseVertices.removeAll(keepingCapacity: true)
        sorted.removeAll(keepingCapacity: true)
        sortedVertices.removeAll(keepingCapacity: true)
        sortedFirstBatch = 0
    }

    private var state: State {
        State(lightIndex: lightIndex, isOrthographic: isOrthographic, testsDepth: depthMode == .nearest && !isFlushing)
    }

    /// Neighboring shapes of one kind are drawn together.
    private func addToBatch(
        _ kind: Batch.Kind, index: Int, geometry: HGeometry? = nil,
        vertices: (start: Int, count: Int) = (0, 0), texture: HTexture? = nil
    ) {
        let state = state
        if let last = batches.last, last.kind == kind, last.state == state, last.first + last.count == index,
           kind != .mesh || (geometry != nil && last.geometry === geometry && last.texture === texture) {
            batches[batches.count - 1].count += 1
            return
        }
        batches.append(Batch(
            kind: kind, first: index, count: 1, state: state, geometry: geometry, texture: texture,
            vertexStart: vertices.start, vertexCount: vertices.count
        ))
    }
}

extension SIMD4<Float> {
    var xyz: SIMD3<Float> { SIMD3(x, y, z) }
}

extension HGraphics {
    /// What applies to everything in a batch.
    struct State: Equatable {
        var lightIndex: Int
        var isOrthographic: Bool
        var testsDepth: Bool
    }

    struct Batch {
        enum Kind: CaseIterable { case rect, mesh, line, join }
        var kind: Kind
        var first: Int
        var count: Int
        var state: State
        /// The triangles of a mesh, or `nil` if they are in `looseVertices`.
        var geometry: HGeometry?
        var texture: HTexture?
        var vertexStart = 0
        var vertexCount = 0
    }

    // Laid out like their namesakes in Shaders.swift. Only 16-byte-aligned
    // fields, so that Swift and Metal agree on the layout.

    struct RectInstance {
        var transform: simd_float4x4
        var centerAndHalfSize: SIMD4<Float>
        var radii: SIMD4<Float>
        var fill: SIMD4<Float>
        var stroke: SIMD4<Float>
        var options: SIMD4<Float>  // stroke width, is an ellipse, -, -
    }

    struct MeshInstance {
        var transform: simd_float4x4
        var color: SIMD4<Float>
        var options: SIMD4<Float>  // textured, seen from both sides, texture needs premultiplying, -
    }

    struct LineInstance {
        var start: SIMD4<Float>  // in camera space; w holds the width
        var end: SIMD4<Float>  // w holds how much to pull it toward the camera
        var color: SIMD4<Float>
    }

    struct JoinInstance {
        var before: SIMD4<Float>
        var corner: SIMD4<Float>  // w holds the width
        var after: SIMD4<Float>  // w holds how much to pull it toward the camera
        var color: SIMD4<Float>
    }

    struct Light {
        var position: SIMD4<Float> = .zero
        var color: SIMD4<Float> = .zero
        var falloff: SIMD4<Float> = .zero
    }

    struct LightSet {
        static let maximumCount = 8

        var ambient = SIMD4<Float>(0, 0, 0, -1)  // w holds the number of lights; -1 means off
        private var lights = (Light(), Light(), Light(), Light(), Light(), Light(), Light(), Light())

        mutating func add(_ light: Light) {
            let count = Int(ambient.w)
            guard count < Self.maximumCount else { return }
            withUnsafeMutableBytes(of: &lights) { $0.bindMemory(to: Light.self)[count] = light }
            ambient.w += 1
        }
    }
}
