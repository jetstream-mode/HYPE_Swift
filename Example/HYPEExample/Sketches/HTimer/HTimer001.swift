import HYPE_Swift

/// A square every quarter of a second.
final class HTimer001: ExampleSketch {
    private let numAssets = 100
    private var numActive = 0
    private var rects: [HRect] = []
    private let colors = HColorPool(hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0x333333, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600)
    private lazy var timer = HTimer(seconds: 0.1, cycles: numAssets)

    override func setup() {
        for _ in 0..<numAssets {
            let rect = HRect(size: Float(70 + (Int.random(in: 0..<3) * 70)), cornerRadius: 14)
            rect.stroke = HStroke(HColor(hex: 0x000000, alpha: 75 / 255), width: 6)
            rect.fill = colors.randomColor()
            rect.position = [Float.random(in: 0..<width), Float.random(in: 0..<height), 0]
            rect.rotation.z = 45
            rect.anchor = .center
            rects.append(rect)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        timer.run()
        if timer.hasFired {
            numActive += 1
        }
        for i in 0..<numActive {
            rects[i].draw(in: g)
        }
        drawGuides()
    }
}
