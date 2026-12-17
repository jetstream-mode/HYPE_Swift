import HYPE_Swift

/// Arcs on a fading canvas.
final class HEllipse006: ExampleSketch {
    private lazy var canvas = HCanvas(width: width, height: height)
    private let d1 = HEllipse(radius: 300)
    private let d2 = HEllipse(radius: 150)
    private let osxR1 = HOscillator(from: 1, to: 360)
    private let oscR2 = HOscillator(from: [0, 0, 0], to: [179, -179, 0])

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 5 / 255
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.position = [centerX, centerY, 0]
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF6600)
        d2.anchor = .center
        d2.position = [centerX, centerY, 0]
        canvas.add(d1)
        canvas.add(d2)
    }

    override func draw() {
        g.background(backgroundColor)
        osxR1.run()
        d1.arc = HEllipse.Arc(end: osxR1.value)
        oscR2.run()
        d2.arc = HEllipse.Arc(start: oscR2.value, end: oscR2.values.y)
        canvas.draw(in: g)
        drawMarker(at: d1.position)
        drawMarker(at: d2.position)
        drawGuides()
    }
}
