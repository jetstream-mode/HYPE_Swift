import HYPE_Swift

/// Stretched textures.
final class HSprite003: ExampleSketch {
    override var backgroundColor: HColor { HColor(hex: 0xFF3300) }
    private lazy var i1 = bitmap("HSprite_tex1.png")
    private lazy var i2 = bitmap("HSprite_tex2.png")
    private lazy var i3 = bitmap("HSprite_tex3.png")
    private lazy var d1 = HSprite(width: 280, height: 280, texture: i1)
    private lazy var d2 = d1.copy()
    private lazy var d3 = HSprite(width: 280, height: 530, texture: i2)
    private lazy var d4 = d3.copy()
    private lazy var d5 = d3.copy()
    private lazy var d6 = d3.copy()
    private lazy var d7 = d3.copy()
    private lazy var d8 = HSprite(width: 280, height: 50, texture: i3)
    private lazy var d9 = d8.copy()
    private lazy var d10 = d8.copy()
    private lazy var d11 = d8.copy()
    private lazy var d12 = d8.copy()

    override func setup() {
        d1.position = [centerX - 440, centerY - 440, 0]
        d2.resize(width: 590, height: 280)
        d2.position = [centerX - 150, centerY - 440, 0]
        d3.position = [centerX - 440, centerY - 150, 0]
        d4.resize(width: 230, height: 230)
        d4.position = [centerX - 150, centerY - 150, 0]
        d5.resize(width: 170, height: 170)
        d5.position = [centerX + 90, centerY - 150, 0]
        d6.resize(width: 110, height: 110)
        d6.position = [centerX + 270, centerY - 150, 0]
        d7.resize(width: 50, height: 50)
        d7.position = [centerX + 390, centerY - 150, 0]
        d8.position = [centerX - 440, centerY + 390, 0]
        d9.resize(width: 230, height: 350)
        d9.position = [centerX - 150, centerY + 90, 0]
        d10.resize(width: 170, height: 410)
        d10.position = [centerX + 90, centerY + 30, 0]
        d11.resize(width: 110, height: 470)
        d11.position = [centerX + 270, centerY - 30, 0]
        d12.resize(width: 50, height: 530)
        d12.position = [centerX + 390, centerY - 90, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11, d12] { shape.draw(in: g) }
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11, d12] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
