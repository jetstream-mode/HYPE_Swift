/// The base class of drawables that have a depth. They are anchored at their center.
open class HDrawable3D: HDrawable {
    public var depth: Float

    public init(width: Float = 100, height: Float = 100, depth: Float = 100) {
        self.depth = depth
        super.init(width: width, height: height)
        anchor = .center
    }
}
