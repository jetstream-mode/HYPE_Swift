import HYPE_Swift

/// Tints from an image.
final class HSprite004: ExampleSketch {
    override var backgroundColor: HColor { HColor(hex: 0xFF3300) }
    private lazy var d1 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex1.jpg"))
    private lazy var d2 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex2.jpg"))
    private lazy var d3 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex3.jpg"))
    private lazy var d4 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex1.png"))
    private lazy var d5 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex2.png"))
    private lazy var d6 = HSprite(size: spriteSize, texture: bitmap("HSprite_tex3.png"))
    private lazy var d7 = HSprite(size: spriteSize, texture: bitmap("HSprite_img1.jpg"))
    private lazy var d8 = HSprite(size: spriteSize, texture: bitmap("HSprite_img2.jpg"))
    private lazy var d9 = HSprite(size: spriteSize, texture: bitmap("HSprite_img3.jpg"))
    private let spriteSize: Float = 225
    private lazy var i1 = HImage(bitmap("HSprite_color.png"))
    private lazy var oscX = HOscillator(from: 0, to: i1.width - 1, frequency: 2, waveform: .saw)
    private let clrMarker = HRect(width: 2, height: 40)

    override func setup() {
        i1.position = .zero
        clrMarker.stroke = nil
        clrMarker.fill = HColor(hex: 0xCCCCCC)
        clrMarker.anchor = .center
        clrMarker.position = [0, 10, 0]
        d1.anchor = .center
        d1.position = [centerX - 275, centerY - 275, 0]
        d2.anchor = .center
        d2.position = [centerX, centerY - 275, 0]
        d3.anchor = .center
        d3.position = [centerX + 275, centerY - 275, 0]
        d4.anchor = .center
        d4.position = [centerX - 275, centerY, 0]
        d5.anchor = .center
        d5.position = [centerX, centerY, 0]
        d6.anchor = .center
        d6.position = [centerX + 275, centerY, 0]
        d7.anchor = .center
        d7.position = [centerX - 275, centerY + 275, 0]
        d8.anchor = .center
        d8.position = [centerX, centerY + 275, 0]
        d9.anchor = .center
        d9.position = [centerX + 275, centerY + 275, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        i1.draw(in: g)
        oscX.run()
        clrMarker.position.x = oscX.value
        clrMarker.draw(in: g)
        let color = i1.bitmap[Int(oscX.value), 1]
        d1.fill = color
        d1.draw(in: g)
        d2.fill = color
        d2.draw(in: g)
        d3.fill = color
        d3.draw(in: g)
        d4.fill = color
        d4.draw(in: g)
        d5.fill = color
        d5.draw(in: g)
        d6.fill = color
        d6.draw(in: g)
        d7.fill = color
        d7.draw(in: g)
        d8.fill = color
        d8.draw(in: g)
        d9.fill = color
        d9.draw(in: g)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
