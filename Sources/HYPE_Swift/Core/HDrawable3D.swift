/// The base class of drawables that have a depth. They are anchored at their center.
open class HDrawable3D: HDrawable {
    public var depth: Float

    public init(width: Float = 100, height: Float = 100, depth: Float = 100) {
        self.depth = depth
        super.init(width: width, height: height)
        anchor = .center
    }

    /// Changes all three sizes.
    public func resize(width: Float, height: Float, depth: Float) {
        resize(width: width, height: height)
        self.depth = depth
    }

    open override func resize(to size: Float) {
        resize(width: size, height: size, depth: size)
    }

    open override func scale(by factor: Float) {
        resize(width: width * factor, height: height * factor, depth: depth * factor)
    }

    /// Puts the anchor at a distance, in stage units, from the left, the top and the back.
    public func setAnchor(x: Float, y: Float, z: Float) {
        setAnchor(x: x, y: y)
        anchor.w = z / (depth == 0 ? 100 : depth)
    }

    /// Where the center is, seen from the anchor.
    var centerOffset: HVector {
        [(0.5 - anchor.u) * width, (0.5 - anchor.v) * height, (0.5 - anchor.w) * depth]
    }

    func copy3DProperties(from other: HDrawable3D) {
        copyProperties(from: other)
        depth = other.depth
    }
}
