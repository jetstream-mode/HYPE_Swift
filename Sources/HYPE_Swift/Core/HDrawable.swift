/// The base class of everything that can be placed on the stage.
///
/// Drawables are classes because behaviors hold on to them and move them.
/// To make your own, subclass and override ``drawShape(in:opacity:)``.
open class HDrawable {
    /// Where the ``anchor`` sits on the stage.
    public var position: HVector = .zero
    public var width: Float
    public var height: Float
    public var anchor: HAnchor = .topLeft

    /// Rotation around each axis, in degrees. Applied in the order x, y, z.
    public var rotation: HVector = .zero

    /// The fill color, or `nil` for no fill.
    public var fill: HColor? = .white
    /// The outline, or `nil` for none.
    public var stroke: HStroke? = HStroke()
    /// Opacity of the whole drawable, from 0 to 1.
    public var alpha: Float = 1
    public var isHidden = false

    public init(width: Float = 100, height: Float = 100) {
        self.width = width
        self.height = height
    }

    /// Draws this object at its position. Call it once a frame from your sketch.
    public final func draw(in g: HGraphics) {
        guard !isHidden, alpha > 0 else { return }
        g.push()
        g.translate(position)
        if rotation.x != 0 { g.rotateX(degrees: rotation.x) }
        if rotation.y != 0 { g.rotateY(degrees: rotation.y) }
        if rotation.z != 0 { g.rotateZ(degrees: rotation.z) }
        drawShape(in: g, opacity: min(alpha, 1))
        g.pop()
    }

    /// Draws the shape itself. The origin is already at ``position``, rotated;
    /// offset the shape by its ``anchor``.
    open func drawShape(in g: HGraphics, opacity: Float) {}
}
