import HYPE_Swift

/// Parts with a changing outline.
final class HShape003: ExampleSketch {
    private lazy var d1 = HShape(svg("HShape_bot1.svg"))
    private var oscSs: [HOscillator] = []
    private var pickedS: [HColor] = []
    private var pickedF: [HColor] = []
    private let colors1 = HColorPool(
        hex: 0x006600, 0x009900, 0x00CC00, 0x00616F, 0x0095A8, 0xFF3300, 0xFF6600, 0xFF9900
    )
    private let colors2 = HColorPool(
        hex: 0xFFFFFF, 0xCCCCCC, 0x999999, 0x666666, 0x333333, 0x242424, 0x111111, 0xFF3300
    )

    override func setup() {
        d1.resize(to: 600)
        d1.stroke = HStroke(.white)
        d1.fill = HColor(hex: 0x111111)
        d1.anchor = .center
        d1.position = [centerX, centerY, 0]
        for _ in 0..<d1.childCount {
            let oscS = HOscillator(
                from: 0.1, to: 5, frequency: Float(Int.random(in: 5..<10)), step: Float(Int.random(in: 0..<999)),
                waveform: .ease
            )
            pickedS.append(colors1.randomColor())
            pickedF.append(colors2.randomColor())
            oscSs.append(oscS)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<d1.childCount {
            oscSs[i].run()
            d1.stroke?.width = oscSs[i].value
            if frameCount % 90 == 0 {
                pickedS[i] = colors1.randomColor()
                pickedF[i] = colors2.randomColor()
            }
            d1.setStyle(ofChild: i, fill: d1.fill, stroke: d1.stroke)
            d1.stroke = HStroke(pickedS[i], width: oscSs[i].value)
            d1.fill = pickedF[i]
        }
        d1.draw(in: g)
        drawGuides()
    }
}
