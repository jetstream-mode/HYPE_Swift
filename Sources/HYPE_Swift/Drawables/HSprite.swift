/// A light rectangle with a texture stretched over it, tinted with ``HDrawable/fill``.
/// Suited to large numbers, such as particles.
public final class HSprite: HDrawable {
    public var texture: HTexture?

    public init(width: Float = 100, height: Float = 100, texture: HTexture? = nil) {
        self.texture = texture
        super.init(width: width, height: height)
    }

    public convenience init(size: Float, texture: HTexture? = nil) {
        self.init(width: size, height: size, texture: texture)
    }

    public override func copy() -> HSprite {
        let copy = HSprite(texture: texture)
        copy.copyProperties(from: self)
        return copy
    }

    public override func drawShape(in g: HGraphics, opacity: Float) {
        guard let fill else { return }
        if let texture {
            g.image(
                texture, x: -anchorOffset.x, y: -anchorOffset.y, width: width, height: height,
                tint: fill, opacity: opacity
            )
        } else {
            g.rect(
                x: -anchorOffset.x, y: -anchorOffset.y, width: width, height: height,
                fill: fill, stroke: nil, opacity: opacity
            )
        }
    }
}
