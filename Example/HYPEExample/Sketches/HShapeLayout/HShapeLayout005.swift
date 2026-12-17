import HYPE_Swift

/// Squares on a map.
final class HShapeLayout005: ExampleSketch {
    private lazy var hitShape = HImage(bitmap("HShapeLayout_theAmericas.png"))
    private let numAssets = 200
    private var rects: [HRect] = []
    private lazy var layout = HShapeLayout(hitShape)
    private let colors = HColorPool(hex: 0xCCE70B, 0x80C41C, 0x40A629, 0x237D26, 0xFF3300, 0xFF6600)

    override func setup() {
        hitShape.resize(width: width, height: height)
        for _ in 0..<numAssets {
            guard let point = layout.next() else { break }
            let rect = HRect(size: Float(7 + Int.random(in: 0..<5) * 7), cornerRadius: 7)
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
