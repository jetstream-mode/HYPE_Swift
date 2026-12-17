/// Holds other drawables together, and has no look of its own.
///
/// Its size, fill and stroke are passed on to its children.
public final class HGroup: HDrawable {
    public override init(width: Float = 100, height: Float = 100) {
        super.init(width: width, height: height)
        transformsChildren = true
        stylesChildren = true
    }

    public override func copy() -> HGroup {
        let copy = HGroup()
        copy.copyProperties(from: self)
        return copy
    }
}
