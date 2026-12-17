/// An image. ``HDrawable/fill`` tints it.
public final class HImage: HDrawable {
    /// The image to show. The size stays as it is when it changes; see ``resetSize()``.
    public var bitmap: HBitmap

    /// Creates a drawable with the size of the image.
    public init(_ bitmap: HBitmap) {
        self.bitmap = bitmap
        super.init(width: Float(bitmap.width), height: Float(bitmap.height))
    }

    /// Returns to the size of the image.
    public func resetSize() {
        resize(width: Float(bitmap.width), height: Float(bitmap.height))
    }

    public override func copy() -> HImage {
        let copy = HImage(bitmap)
        copy.copyProperties(from: self)
        return copy
    }

    /// Clear pixels do not count.
    public override func containsLocal(x: Float, y: Float) -> Bool {
        guard width > 0, height > 0 else { return false }
        let column = (x * Float(bitmap.width) / width).rounded()
        let row = (y * Float(bitmap.height) / height).rounded()
        return bitmap[Int(column), Int(row)].alpha > 0
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        guard let fill else { return }
        g.image(
            bitmap, x: -anchorOffset.x, y: -anchorOffset.y, width: width, height: height,
            tint: fill, opacity: opacity
        )
    }
}
