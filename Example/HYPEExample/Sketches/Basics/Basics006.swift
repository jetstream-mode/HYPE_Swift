import HYPE_Swift

/// Touch a shape to pick it.
final class Basics006: ExampleSketch {
    private let numAssets = 8
    private var rects: [HRect] = []
    private lazy var dBorder = HRect(width: rects[0].width + 12, height: rects[0].height + 12, cornerRadius: 14)
    private lazy var dArrow = HShape(svg("Basics_arrow.svg"))
    private let d1 = HText("touch to update the hit area", size: 22)

    override func setup() {
        for i in 0..<numAssets {
            let rect: HRect
            if i < 4 {
                rect = HRect(width: 167, height: 308)
                rect.position = [Float(77 + (i * 193)), 91, 0]
            } else {
                rect = HRect(width: 167, height: 167)
                rect.position = [Float(77 + ((i - 4) * 193)), 491, 0]
            }
            rect.cornerRadius = 11
            rect.stroke = HStroke(HColor(hex: 0x181818), width: 2)
            rect.fill = HColor(hex: 0x333333)
            rects.append(rect)
        }
        dBorder.stroke = HStroke(HColor(hex: 0xFF6600), width: 2)
        dBorder.fill = nil
        dBorder.position = [rects[0].position.x - 6, rects[0].position.y - 6, 0]
        dArrow.overridesStyle = true
        dArrow.stroke = nil
        dArrow.fill = HColor(hex: 0xFF3300)
        dArrow.anchor = .center
        dArrow.resize(to: 56)
        dArrow.rotation.z = 90
        dArrow.position = [rects[0].position.x + (rects[0].width / 2), rects[0].position.y - 42, 0]
        dBorder.isHidden = true
        dArrow.isHidden = true
        d1.fill = HColor(hex: 0x666666)
        d1.position = [rects[0].position.x, height - 100, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            if isTouching && rects[i].contains(touchLocation) {
                dBorder.resize(width: rects[i].width + 12, height: rects[i].height + 12)
                dBorder.position = [rects[i].position.x - 6, rects[i].position.y - 6, 0]
                dArrow.position = [rects[i].position.x + (rects[i].width / 2), rects[i].position.y - 42, 0]
            }
            rects[i].draw(in: g)
        }
        for shape in [dBorder, dArrow, d1] { shape.draw(in: g) }
        drawGuides()
    }

    override func touchBegan() {
        dBorder.isHidden = false
        dArrow.isHidden = false
    }
}
