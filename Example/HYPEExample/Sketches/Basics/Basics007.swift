import HYPE_Swift

/// Hold a finger on a shape to pick it.
final class Basics007: ExampleSketch {
    private let numAssets = 8
    private var rects: [HRect] = []
    private lazy var dBorder = HRect(width: rects[0].width + 12, height: rects[0].height + 12, cornerRadius: 14)
    private lazy var dArrow = HShape(svg("Basics_arrow.svg"))
    private let d1 = HText("hold a finger on a hit area to pick it", size: 22)
    private let numArcs = 3
    private var dArcs: [HShape] = []
    private var rotators: [HRotate] = []
    private let arcFile: [String] = ["Basics_arc2.svg", "Basics_arc3.svg", "Basics_arc1.svg"]
    private let arcScale: [Float] = [1.4, 0.9, 0.63]
    private let arcSpeed: [Float] = [2, -3, 4]
    private lazy var follow = HFollow(position: [centerX, centerY, 0])
    private let dProgressBorder = HRect(width: 140, height: 34, cornerRadius: 7)
    private let dProgressBar = HRect(width: 128, height: 22)
    private var progressMax: Float = 0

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
        for i in 0..<numArcs {
            let rotator = HRotate(z: arcSpeed[i])
            let dArc = HShape(svg(arcFile[i]))
            dArc.scale(by: arcScale[i])
            rotators.append(rotator)
            dArcs.append(dArc)
        }
        dProgressBorder.stroke = HStroke(HColor(hex: 0x0095A8), width: 2)
        dProgressBorder.fill = nil
        dProgressBorder.setAnchor(x: 70, y: -70)
        dProgressBorder.isHidden = true
        progressMax = dProgressBar.width
        dProgressBar.cornerRadius = 4
        dProgressBar.stroke = HStroke(HColor(hex: 0x00616F))
        dProgressBar.fill = HColor(hex: 0x00616F)
        dProgressBar.position = [-dProgressBorder.anchorOffset.x + 6, -dProgressBorder.anchorOffset.y + 6, 0]
        dProgressBar.width = 0
        dProgressBorder.add(dProgressBar)
        d1.fill = HColor(hex: 0x666666)
        d1.position = [rects[0].position.x, height - 100, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        var hit = -1
        for i in 0..<numAssets {
            if rects[i].contains(touchLocation) {
                hit = i
            }
            rects[i].draw(in: g)
        }
        if hit == -1 {
            dProgressBorder.isHidden = true
            dProgressBar.width = 0
        } else {
            dProgressBorder.isHidden = false
            if dProgressBar.width < progressMax {
                dProgressBar.width = min(dProgressBar.width + 2, progressMax)
            } else {
                dBorder.resize(width: rects[hit].width + 12, height: rects[hit].height + 12)
                dBorder.position = [rects[hit].position.x - 6, rects[hit].position.y - 6, 0]
                dArrow.position = [rects[hit].position.x + (rects[hit].width / 2), rects[hit].position.y - 42, 0]
            }
        }
        dBorder.draw(in: g)
        dArrow.draw(in: g)
        if hasBeenTouched { follow.goal = touchLocation }
        follow.run()
        for i in 0..<numArcs {
            rotators[i].run()
            dArcs[i].rotation.z = rotators[i].rotation.z
            dArcs[i].position = follow.position
            dArcs[i].draw(in: g)
        }
        dProgressBorder.position = follow.position
        dProgressBorder.draw(in: g)
        d1.draw(in: g)
        drawGuides()
    }
}
