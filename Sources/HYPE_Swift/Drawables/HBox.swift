/// A 3D box.
public final class HBox: HDrawable3D {
    public override init(width: Float = 100, height: Float = 100, depth: Float = 100) {
        super.init(width: width, height: height, depth: depth)
    }

    /// Creates a cube.
    public convenience init(size: Float) {
        self.init(width: size, height: size, depth: size)
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        g.box(
            center: HVector((0.5 - anchor.u) * width, (0.5 - anchor.v) * height, (0.5 - anchor.w) * depth),
            width: width, height: height, depth: depth,
            fill: fill, stroke: stroke, opacity: opacity
        )
    }
}
