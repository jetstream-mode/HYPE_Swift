/// A rectangle, with optional rounded corners.
public final class HRect: HDrawable {
    /// The radius of each corner.
    public struct CornerRadii: Hashable, Sendable {
        public var topLeft: Float
        public var topRight: Float
        public var bottomRight: Float
        public var bottomLeft: Float

        public init(topLeft: Float = 0, topRight: Float = 0, bottomRight: Float = 0, bottomLeft: Float = 0) {
            self.topLeft = topLeft
            self.topRight = topRight
            self.bottomRight = bottomRight
            self.bottomLeft = bottomLeft
        }

        public init(_ radius: Float) {
            self.init(topLeft: radius, topRight: radius, bottomRight: radius, bottomLeft: radius)
        }
    }

    public var cornerRadii: CornerRadii

    /// The radius of all corners at once. Reads the top left one.
    public var cornerRadius: Float {
        get { cornerRadii.topLeft }
        set { cornerRadii = CornerRadii(newValue) }
    }

    public init(width: Float = 100, height: Float = 100, cornerRadius: Float = 0) {
        cornerRadii = CornerRadii(cornerRadius)
        super.init(width: width, height: height)
    }

    /// Creates a square.
    public convenience init(size: Float, cornerRadius: Float = 0) {
        self.init(width: size, height: size, cornerRadius: cornerRadius)
    }

    public override func copy() -> HRect {
        let copy = HRect()
        copy.copyProperties(from: self)
        copy.cornerRadii = cornerRadii
        return copy
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        g.rect(
            x: -width * anchor.u, y: -height * anchor.v,
            width: width, height: height,
            cornerRadii: cornerRadii,
            fill: fill, stroke: stroke, opacity: opacity
        )
    }
}
