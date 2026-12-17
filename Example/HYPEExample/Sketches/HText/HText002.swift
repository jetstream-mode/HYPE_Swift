import HYPE_Swift

/// Random letters.
final class HText002: ExampleSketch {
    private let numAssets = 100
    private var texts: [HText] = []
    private let letters: [String] = ["q", "w", "e", "r", "t", "y"]
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var font1 = font("HText_DroidSerifBoldItalic.ttf")

    override func setup() {
        for _ in 0..<numAssets {
            let text = HText(letters[Int.random(in: 0..<letters.count)], size: 24, font: font1)
            text.fill = colors.randomColor()
            text.scale(by: Float((Int.random(in: 0..<10) * 2) + 1))
            text.anchor = .center
            text.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            texts.append(text)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.depthMode = .drawingOrder
        texts.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
