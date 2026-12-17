import Foundation

/// A cylinder, standing upright. With different radii it becomes a cone.
public final class HCylinder: HDrawable3D {
    /// The number of sides. Anything below 3 counts as 3.
    public var sides = 72 { didSet { geometry = nil } }
    /// The radius of the top, as a share of the size: 0.5 fills the width, and 0 makes a tip.
    public var topRadius: Float = 0.5 { didSet { geometry = nil } }
    /// The radius of the bottom, as a share of the size.
    public var bottomRadius: Float = 0.5 { didSet { geometry = nil } }
    public var hasTop = true
    public var hasBottom = true
    /// Whether the edges between the sides have an outline too, and not just the top and bottom.
    public var strokesSides = false
    /// An image that goes around the sides.
    public var texture: HTexture?

    private var geometry: (sides: HGeometry, top: HGeometry, bottom: HGeometry)?

    public override init(width: Float = 100, height: Float = 100, depth: Float = 100) {
        super.init(width: width, height: height, depth: depth)
    }

    public convenience init(size: Float) {
        self.init(width: size, height: size, depth: size)
    }

    public override func copy() -> HCylinder {
        let copy = HCylinder()
        copy.copy3DProperties(from: self)
        copy.sides = sides
        copy.topRadius = topRadius
        copy.bottomRadius = bottomRadius
        copy.hasTop = hasTop
        copy.hasBottom = hasBottom
        copy.strokesSides = strokesSides
        copy.texture = texture
        copy.geometry = geometry
        return copy
    }

    private var sideCount: Int { max(sides, 3) }

    private func corner(_ index: Int, top: Bool) -> HVector {
        // The same direction as the original, which matters for the texture.
        let angle = -Float(index) / Float(sideCount) * 2 * .pi
        let radius = top ? topRadius : bottomRadius
        return [radius * cos(angle), top ? -0.5 : 0.5, radius * sin(angle)]
    }

    private func makeGeometry() -> (sides: HGeometry, top: HGeometry, bottom: HGeometry) {
        var around: [MeshVertex] = []
        for i in 0..<sideCount {
            let (a, b) = (corner(i, top: true), corner(i + 1, top: true))
            let (c, d) = (corner(i, top: false), corner(i + 1, top: false))
            let (u, v) = (Float(i) / Float(sideCount), Float(i + 1) / Float(sideCount))
            // With a tip at the top, a and b are the same; then c and d still show the direction.
            let normal = crossProduct((b - a) + (d - c), (c - a) + (d - b)).normalized
            let corners = [
                MeshVertex(a, normal: normal, uv: [u, 0]), MeshVertex(b, normal: normal, uv: [v, 0]),
                MeshVertex(d, normal: normal, uv: [v, 1]), MeshVertex(c, normal: normal, uv: [u, 1])
            ]
            around += [corners[0], corners[1], corners[2], corners[0], corners[2], corners[3]]
        }
        func lid(top: Bool) -> HGeometry {
            let normal: HVector = [0, top ? -1 : 1, 0]
            return HGeometry((1..<sideCount - 1).flatMap { i in
                [corner(0, top: top), corner(i, top: top), corner(i + 1, top: top)].map { MeshVertex($0, normal: normal) }
            })
        }
        return (HGeometry(around), lid(top: true), lid(top: false))
    }

    private func crossProduct(_ a: HVector, _ b: HVector) -> HVector {
        [a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x]
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        let geometry = geometry ?? makeGeometry()
        self.geometry = geometry
        let (showsTop, showsBottom) = (hasTop && topRadius != 0, hasBottom && bottomRadius != 0)
        let size = HVector(width, height, depth)

        if let fill {
            g.push()
            g.translate(centerOffset)
            g.scale(size)
            if showsTop { g.draw(geometry.top, color: fill, opacity: opacity) }
            if showsBottom { g.draw(geometry.bottom, color: fill, opacity: opacity) }
            g.draw(geometry.sides, color: fill, opacity: opacity, texture: texture)
            g.pop()
        }
        if let stroke {
            func point(_ index: Int, top: Bool) -> HVector { centerOffset + corner(index, top: top) * size }
            func ring(top: Bool) {
                g.polyline((0..<sideCount).map { point($0, top: top) }, isClosed: true, stroke: stroke, opacity: opacity)
            }
            if showsTop || strokesSides { ring(top: true) }
            if showsBottom || strokesSides { ring(top: false) }
            if strokesSides {
                for i in 0..<sideCount {
                    g.line(from: point(i, top: true), to: point(i, top: false), stroke: stroke, opacity: opacity)
                }
            }
        }
    }
}
