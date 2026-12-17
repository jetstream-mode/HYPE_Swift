import HYPE_Swift

/// Squares inside a rectangle.
final class HShapeLayout001: ExampleSketch {
    private let hitShape = HRect(width: 560, height: 448)
    private let numAssets = 200
    private var rects: [HRect] = []
    private lazy var layout = HShapeLayout(hitShape)
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)

    override func setup() {
        hitShape.stroke = nil
        hitShape.fill = HColor(hex: 0x237D26)
        hitShape.anchor = .center
        hitShape.position = [centerX, centerY, 0]
        for _ in 0..<numAssets {
            guard let point = layout.next() else { break }
            let rect = HRect(size: Float(7 + Int.random(in: 0..<10) * 7), cornerRadius: 7)
            rect.stroke = nil
            rect.fill = colors.randomColor()
            rect.anchor = .center
            rect.rotation.z = 45
            rect.position = point
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        hitShape.draw(in: g)
        rects.forEach { $0.draw(in: g) }
        drawGuides()
    }
}
