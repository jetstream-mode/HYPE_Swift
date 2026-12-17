/// Takes colors from an image, at the place of the drawable.
public struct HPixelColorist: HColorist {
    public var bitmap: HBitmap
    /// Where the top left corner of the image is on the stage.
    public var offset: HVector
    public var parts: HColorParts

    public init(_ bitmap: HBitmap, offset: HVector = .zero, parts: HColorParts = .all) {
        self.bitmap = bitmap
        self.offset = offset
        self.parts = parts
    }

    /// Stretches the image to a size, such as that of the stage.
    public init(_ bitmap: HBitmap, width: Int, height: Int, parts: HColorParts = .all) {
        self.init(bitmap.resized(width: width, height: height), parts: parts)
    }

    /// The color at a point. Outside the image it is clear.
    public func color(at point: HVector) -> HColor {
        bitmap[Int((point.x - offset.x).rounded()), Int((point.y - offset.y).rounded())]
    }

    /// Where the image is clear, or ends, drawables keep their color.
    public func color(at point: HVector, base: HColor) -> HColor? {
        let color = color(at: point)
        return color.alpha > 0 ? color : nil
    }
}
