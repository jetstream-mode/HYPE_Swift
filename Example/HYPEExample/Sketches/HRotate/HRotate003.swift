import HYPE_Swift

/// Around x, y and z.
final class HRotate003: ExampleSketch {
    private let d1 = HBox(size: 105)
    private let d2 = HBox(size: 105)
    private let d3 = HBox(size: 105)
    private let r1 = HRotate(x: 1, y: 0, z: 0)
    private let r2 = HRotate(x: 0, y: 1, z: 0)
    private let r3 = HRotate(x: 0, y: 0, z: 1)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
        d1.position = [centerX - 245, centerY, 0]
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF3300)
        d2.position = [centerX, centerY, 0]
        d3.stroke = nil
        d3.fill = HColor(hex: 0xFF3300)
        d3.position = [centerX + 245, centerY, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        g.lights()
        r1.run()
        d1.rotation.x = r1.rotation.x
        d1.draw(in: g)
        r2.run()
        d2.rotation.y = r2.rotation.y
        d2.draw(in: g)
        r3.run()
        d3.rotation.z = r3.rotation.z
        d3.draw(in: g)
        drawGuides()
        g.line(
            from: [centerX - (245 + 105), centerY, 0], to: [centerX - (245 - 105), centerY, 0],
            stroke: HStroke(HColor(hex: 0x00CC00), width: 2)
        )
        g.line(
            from: [centerX, centerY - 105, 0], to: [centerX, centerY + 105, 0],
            stroke: HStroke(HColor(hex: 0x00CC00), width: 2)
        )
        g.line(
            from: [centerX + 245, centerY, -140], to: [centerX + 245, centerY, 140],
            stroke: HStroke(HColor(hex: 0x00CC00), width: 2)
        )
    }
}
