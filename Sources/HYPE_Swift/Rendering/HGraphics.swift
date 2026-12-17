import Foundation
import simd

/// The drawing surface handed to ``HSketch/draw(in:)``.
///
/// It works like Processing's P3D renderer: shapes are drawn in call order on
/// a stage with y pointing down, seen through a perspective camera that shows
/// z = 0 at actual size. Something nearer covers something further away; at
/// equal depth, the later one wins.
public final class HGraphics {
    /// The stage size.
    public private(set) var width: Float = 0
    public private(set) var height: Float = 0

    private var transform = matrix_identity_float4x4
    private var transformStack: [simd_float4x4] = []
    private var isLit = false

    // What was drawn this frame, read by HRenderer.
    private(set) var backgroundColor = HColor.clear
    private(set) var batches: [Batch] = []
    private(set) var rects: [RectInstance] = []
    private(set) var boxes: [BoxInstance] = []
    private(set) var lines: [LineInstance] = []

    init() {}

    // MARK: Stage

    /// Fills the whole view with a color, covering everything drawn so far this frame.
    public func background(_ color: HColor) {
        backgroundColor = color
        removeAllDrawing()
    }

    /// Lights everything drawn after this call, until the end of the frame:
    /// half ambient light, half light shining from the viewer into the stage.
    public func lights() {
        isLit = true
    }

    /// Turns the lights off for everything drawn after this call.
    public func noLights() {
        isLit = false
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

    private static func sinCos(_ degrees: Float) -> (Float, Float) {
        let radians = degrees * .pi / 180
        return (sin(radians), cos(radians))
    }

    // MARK: Shapes

    public func line(from start: HVector, to end: HVector, stroke: HStroke = HStroke(), opacity: Float = 1) {
        guard stroke.width > 0 else { return }
        var a = (transform * SIMD4(start, 1))
        var b = (transform * SIMD4(end, 1))

        // Cut off what is behind the camera; it cannot be projected.
        let nearest = -cameraDistance / 10
        guard a.z < nearest || b.z < nearest else { return }
        if a.z > nearest { a += (b - a) * ((nearest - a.z) / (b.z - a.z)) }
        if b.z > nearest { b += (a - b) * ((nearest - b.z) / (a.z - b.z)) }

        a.w = stroke.width
        lines.append(LineInstance(start: a, end: b, color: stroke.color.premultiplied(by: opacity)))
        addToBatch(.line)
    }

    public func rect(
        x: Float, y: Float, width: Float, height: Float,
        cornerRadii: HRect.CornerRadii = .init(),
        fill: HColor? = .white, stroke: HStroke? = HStroke(), opacity: Float = 1
    ) {
        let stroke = stroke.flatMap { $0.width > 0 ? $0 : nil }
        guard fill != nil || stroke != nil else { return }
        let half = SIMD2(width, height) / 2
        let radii = SIMD4(cornerRadii.topLeft, cornerRadii.topRight, cornerRadii.bottomRight, cornerRadii.bottomLeft)
        rects.append(RectInstance(
            transform: transform,
            centerAndHalfSize: SIMD4(x + half.x, y + half.y, abs(half.x), abs(half.y)),
            radii: simd_clamp(radii, .zero, SIMD4(repeating: min(abs(half.x), abs(half.y)))),
            fill: fill?.premultiplied(by: opacity) ?? .zero,
            stroke: stroke?.color.premultiplied(by: opacity) ?? .zero,
            options: SIMD4(stroke?.width ?? 0, isLit ? 1 : 0, 0, 0)
        ))
        addToBatch(.rect)
    }

    public func box(
        center: HVector = .zero, width: Float, height: Float, depth: Float,
        fill: HColor? = .white, stroke: HStroke? = HStroke(), opacity: Float = 1
    ) {
        if let fill {
            boxes.append(BoxInstance(
                transform: transform,
                center: SIMD4(center, isLit ? 1 : 0),
                size: SIMD4(width, height, depth, 0),
                fill: fill.premultiplied(by: opacity)
            ))
            addToBatch(.box)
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

    // MARK: Frame

    /// How far the camera is from z = 0: far enough for a 60° view to span the stage height.
    var cameraDistance: Float { height / 2 / tan(.pi / 6) }

    func beginFrame(width: Float, height: Float) {
        self.width = width
        self.height = height
        backgroundColor = .clear
        isLit = false
        transformStack.removeAll(keepingCapacity: true)
        // The camera looks straight at the center of the stage.
        transform = matrix_identity_float4x4
        translate(HVector(-width / 2, -height / 2, -cameraDistance))
        removeAllDrawing()
    }

    private func removeAllDrawing() {
        batches.removeAll(keepingCapacity: true)
        rects.removeAll(keepingCapacity: true)
        boxes.removeAll(keepingCapacity: true)
        lines.removeAll(keepingCapacity: true)
    }

    /// Neighboring shapes of one kind are drawn together.
    private func addToBatch(_ kind: Batch.Kind) {
        if let last = batches.indices.last, batches[last].kind == kind {
            batches[last].count += 1
            return
        }
        let first = switch kind {
        case .rect: rects.count - 1
        case .box: boxes.count - 1
        case .line: lines.count - 1
        }
        batches.append(Batch(kind: kind, first: first, count: 1))
    }
}

extension HGraphics {
    struct Batch {
        enum Kind: CaseIterable { case rect, box, line }
        var kind: Kind
        var first: Int
        var count: Int
    }

    // Laid out like their namesakes in Shaders.swift. Only 16-byte-aligned
    // fields, so that Swift and Metal agree on the layout.

    struct RectInstance {
        var transform: simd_float4x4
        var centerAndHalfSize: SIMD4<Float>
        var radii: SIMD4<Float>
        var fill: SIMD4<Float>
        var stroke: SIMD4<Float>
        var options: SIMD4<Float>  // stroke width, lit, -, -
    }

    struct BoxInstance {
        var transform: simd_float4x4
        var center: SIMD4<Float>  // xyz, lit
        var size: SIMD4<Float>
        var fill: SIMD4<Float>
    }

    struct LineInstance {
        var start: SIMD4<Float>  // in camera space; w holds the width
        var end: SIMD4<Float>
        var color: SIMD4<Float>
    }
}
