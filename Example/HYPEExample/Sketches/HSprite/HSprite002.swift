import HYPE_Swift

/// Six textures.
final class HSprite002: ExampleSketch {
    override var backgroundColor: HColor { HColor(hex: 0xFF3300) }
    private lazy var d1 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex1.jpg"))
    private lazy var d2 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex2.jpg"))
    private lazy var d3 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex3.jpg"))
    private lazy var d4 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex1.png"))
    private lazy var d5 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex2.png"))
    private lazy var d6 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex3.png"))
    private let spriteSize: Float = 225
    private let mX: Float = 275
    private let mY: Float = 150

    override func setup() {
        d1.anchor = .center
        d1.position = [centerX - mX, centerY - mY, 0]
        d2.anchor = .center
        d2.position = [centerX, centerY - mY, 0]
        d3.anchor = .center
        d3.position = [centerX + mX, centerY - mY, 0]
        d4.anchor = .center
        d4.position = [centerX - mX, centerY + mY, 0]
        d5.anchor = .center
        d5.position = [centerX, centerY + mY, 0]
        d6.anchor = .center
        d6.position = [centerX + mX, centerY + mY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6] { shape.draw(in: g) }
        for shape in [d1, d2, d3, d4, d5, d6] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
