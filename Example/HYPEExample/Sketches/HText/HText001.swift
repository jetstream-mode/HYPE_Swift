import HYPE_Swift

/// Four fonts.
final class HText001: ExampleSketch {
    private let m: Float = 140
    private lazy var font1 = font("HText_DroidSerifRegular.ttf")
    private lazy var font2 = font("HText_DroidSerifItalic.ttf")
    private lazy var font3 = font("HText_DroidSerifBold.ttf")
    private lazy var font4 = font("HText_DroidSerifBoldItalic.ttf")
    private lazy var d1 = HText("T / L", size: 48, font: font2)
    private lazy var d2 = HText("T / C", size: 48, font: font2)
    private lazy var d3 = HText("T / R", size: 48, font: font2)
    private lazy var d4 = HText("C / L", size: 48, font: font3)
    private lazy var d5 = HText("C / C", size: 48, font: font3)
    private lazy var d6 = HText("C / R", size: 48, font: font3)
    private lazy var d7 = HText("B / L", size: 48, font: font4)
    private lazy var d8 = HText("B / C", size: 48, font: font4)
    private lazy var d9 = HText("B / R", size: 48, font: font4)
    private lazy var d10 = HText("working with type / DroidSerif-Regular.ttf / 18pt", size: 18, font: font1)
    private lazy var d11 = HText("DroidSerif-Italic.ttf / 48pt", size: 18, font: font2)
    private lazy var d12 = HText("DroidSerif-Bold.ttf / 48pt", size: 18, font: font3)
    private lazy var d13 = HText("DroidSerif-BoldItalic.ttf / 48pt", size: 18, font: font4)

    override func setup() {
        d1.fill = .white
        d1.anchor = .center
        d1.position = [m, m, 0]
        d2.fill = .white
        d2.anchor = .center
        d2.position = [centerX, m, 0]
        d3.fill = .white
        d3.anchor = .center
        d3.position = [width - m, m, 0]
        d4.fill = HColor(hex: 0xCCCCCC)
        d4.anchor = .center
        d4.position = [m, centerY, 0]
        d5.fill = HColor(hex: 0xCCCCCC)
        d5.anchor = .center
        d5.position = [centerX, centerY, 0]
        d6.fill = HColor(hex: 0xCCCCCC)
        d6.anchor = .center
        d6.position = [width - m, centerY, 0]
        d7.fill = HColor(hex: 0x999999)
        d7.anchor = .center
        d7.position = [m, height - m, 0]
        d8.fill = HColor(hex: 0x999999)
        d8.anchor = .center
        d8.position = [centerX, height - m, 0]
        d9.fill = HColor(hex: 0x999999)
        d9.anchor = .center
        d9.position = [width - m, height - m, 0]
        d10.fill = HColor(hex: 0x0095A8)
        d10.position = [70, 42, 0]
        d11.fill = HColor(hex: 0xFF3300)
        d11.position = [70, m + 56, 0]
        d12.fill = HColor(hex: 0xFF6600)
        d12.position = [70, centerY + 56, 0]
        d13.fill = HColor(hex: 0xFF9900)
        d13.position = [70, height - m + 56, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9, d10, d11, d12, d13] { shape.draw(in: g) }
    }
}
