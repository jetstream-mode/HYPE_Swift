import HYPE_Swift

/// Arcs that open and close.
final class HEllipse005: ExampleSketch {
    private lazy var m = width / 4
    private let d1 = HEllipse(radius: 60)
    private let d2 = HEllipse(radius: 60)
    private let d3 = HEllipse(radius: 60)
    private let oscR1 = HOscillator(from: 0, to: 180)
    private let oscR2 = HOscillator(from: 1, to: 360)
    private let oscR3 = HOscillator(from: [0, 0, 0], to: [45, -45, 0], frequency: 5)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.position = [centerX - m, centerY, 0]
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF6600)
        d2.anchor = .center
        d2.position = [centerX, centerY, 0]
        d3.stroke = nil
        d3.fill = HColor(hex: 0xFF9900)
        d3.anchor = .center
        d3.position = [centerX + m, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        oscR1.run()
        d1.arc = HEllipse.Arc(start: oscR1.value)
        d1.draw(in: g)
        oscR2.run()
        d2.arc = HEllipse.Arc(end: oscR2.value)
        d2.draw(in: g)
        oscR3.run()
        d3.arc = HEllipse.Arc(start: oscR3.value, end: oscR3.values.y)
        d3.draw(in: g)
        for shape in [d1, d2, d3] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
