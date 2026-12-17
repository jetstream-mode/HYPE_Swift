import HYPE_Swift

/// Tints and transparency.
final class HImage004: ExampleSketch {
    override var backgroundColor: HColor { .black }
    private lazy var i1 = bitmap("sintra.jpg")
    private lazy var i2 = bitmap("HImage_bg.jpg")
    private lazy var d1 = HImage(i1)
    private lazy var d2 = d1.copy()
    private lazy var d3 = d1.copy()
    private lazy var d4 = d1.copy()
    private lazy var d5 = d4.copy()
    private lazy var d6 = d4.copy()
    private let d7 = HText("Cyan Tint")
    private lazy var d8 = d7.copy()
    private lazy var d9 = d7.copy()
    private lazy var d10 = d7.copy()

    override func setup() {
        d1.resize(to: centerX)
        d1.position = .zero
        d2.position = [centerX, 0, 0]
        d3.position = [0, centerY, 0]
        d4.resize(to: centerX / 2)
        d4.position = [centerX, centerY, 0]
        d5.position = [centerX + (centerX / 2), centerY, 0]
        d6.position = [centerX, centerY + (centerY / 2), 0]
        d1.fill = HColor(hex: 0x00FFFF)
        d2.fill = HColor(hex: 0xFF00FF)
        d3.fill = HColor(hex: 0xFFFF00)
        d4.fill = HColor(hex: 0x00FFFF, alpha: 200 / 255)
        d5.fill = HColor(hex: 0x00FFFF, alpha: 150 / 255)
        d6.fill = HColor(hex: 0x00FFFF, alpha: 100 / 255)
        d7.anchor = .top
        d7.fill = .white
        d7.position = [centerX / 2, 14, 0]
        d8.text = "Magenta Tint"
        d8.position += [centerX, 0, 0]
        d9.text = "Yellow Tint"
        d9.position += [0, centerY, 0]
        d10.text = "Cyan + Alpha Tint"
        d10.position += [centerX, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        g.image(i2, x: 0, y: 0, width: width, height: height)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9, d10] { shape.draw(in: g) }
        drawGuides()
    }
}
