/// A sphere.
public final class HSphere: HDrawable3D {
    /// The number of points around it, or `nil` to use ``HGraphics/sphereDetail``.
    public var detail: Int?

    public init(radius: Float = 50, detail: Int? = nil) {
        self.detail = detail
        super.init(width: radius * 2, height: radius * 2, depth: radius * 2)
    }

    /// The radius. With different sizes in different directions, reads half the width.
    public var radius: Float {
        get { width / 2 }
        set { resize(to: newValue * 2) }
    }

    public override func copy() -> HSphere {
        let copy = HSphere(detail: detail)
        copy.copy3DProperties(from: self)
        return copy
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        g.sphere(
            center: centerOffset, radii: [width / 2, height / 2, depth / 2], detail: detail,
            fill: fill, stroke: stroke, opacity: opacity
        )
    }
}
