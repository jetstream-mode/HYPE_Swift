/// Random points inside a drawable, such as an ``HPath`` or an ``HText``.
///
/// It ends when it cannot find a point, for example in an image that is all clear.
public struct HShapeLayout: HLayout {
    public var shape: HDrawable
    /// Moves all points by this much.
    public var offset: HVector
    /// How often to try before giving up.
    public var attempts = 1024
    public var currentIndex = 0

    public init(_ shape: HDrawable, offset: HVector = .zero) {
        self.shape = shape
        self.offset = offset
    }

    public mutating func next() -> HVector? {
        currentIndex += 1
        let bounds = shape.bounds
        guard bounds.width > 0, bounds.height > 0 else { return nil }
        for _ in 0..<attempts {
            let point = HVector(
                Float(.random(in: bounds.minX...bounds.maxX)), Float(.random(in: bounds.minY...bounds.maxY)), 0
            )
            if shape.contains(point) { return point + offset }
        }
        return nil
    }
}
