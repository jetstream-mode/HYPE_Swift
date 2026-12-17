import HYPE_Swift

/// Paths with images.
final class HPath007: ExampleSketch {
    private lazy var i1 = bitmap("HPath_tex1.png")
    private lazy var i2 = bitmap("HPath_tex2.png")
    private lazy var i3 = bitmap("HPath_tex3.png")
    private let d1 = HPath.star(points: 5, depth: 0.75)
    private let d2 = HPath.star(points: 5, depth: 0.50)
    private let d3 = HPath.star(points: 5, depth: 0.25)
    private let d4 = HPath.polygon(sides: 6)
    private let d5 = HPath.polygon(sides: 7)
    private let d6 = HPath.polygon(sides: 8)
    private let d7 = HPath.triangle(.isosceles, pointing: .up)
    private let d8 = HPath.triangle(.isosceles, pointing: .right)
    private let d9 = HPath.triangle(.isosceles, pointing: .down)

    override func setup() {
        d1.texture = i1
        d1.resize(to: 200)
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF9900)
        d1.setAnchor(x: 100, y: 100)
        d1.rotation.z = -90
        d1.position = [centerX - 275, centerY - 275, 0]
        d2.texture = i1
        d2.resize(to: 200)
        d2.stroke = nil
        d2.fill = HColor(hex: 0xFF6600)
        d2.setAnchor(x: 100, y: 100)
        d2.rotation.z = -90
        d2.position = [centerX, centerY - 275, 0]
        d3.texture = i1
        d3.resize(to: 200)
        d3.stroke = nil
        d3.fill = HColor(hex: 0xFF3300)
        d3.setAnchor(x: 100, y: 100)
        d3.rotation.z = -90
        d3.position = [centerX + 275, centerY - 275, 0]
        d4.texture = i2
        d4.resize(to: 200)
        d4.stroke = nil
        d4.fill = HColor(hex: 0xFF9900)
        d4.setAnchor(x: 100, y: 100)
        d4.rotation.z = -90
        d4.position = [centerX - 275, centerY, 0]
        d5.texture = i2
        d5.resize(to: 200)
        d5.stroke = nil
        d5.fill = HColor(hex: 0xFF6600)
        d5.setAnchor(x: 100, y: 100)
        d5.rotation.z = -90
        d5.position = [centerX, centerY, 0]
        d6.texture = i2
        d6.resize(to: 200)
        d6.stroke = nil
        d6.fill = HColor(hex: 0xFF3300)
        d6.setAnchor(x: 100, y: 100)
        d6.rotation.z = -90
        d6.position = [centerX + 275, centerY, 0]
        d7.texture = i3
        d7.resize(to: 200)
        d7.stroke = nil
        d7.fill = HColor(hex: 0xFF9900)
        d7.setAnchor(x: 100, y: 100)
        d7.rotation.z = -90
        d7.position = [centerX - 275, centerY + 275, 0]
        d8.texture = i3
        d8.resize(to: 200)
        d8.stroke = nil
        d8.fill = HColor(hex: 0xFF6600)
        d8.setAnchor(x: 100, y: 100)
        d8.rotation.z = -90
        d8.position = [centerX, centerY + 275, 0]
        d9.texture = i3
        d9.resize(to: 200)
        d9.stroke = nil
        d9.fill = HColor(hex: 0xFF3300)
        d9.setAnchor(x: 100, y: 100)
        d9.rotation.z = -90
        d9.position = [centerX + 275, centerY + 275, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { shape.draw(in: g) }
        for shape in [d1, d2, d3, d4, d5, d6, d7, d8, d9] { drawMarker(at: shape.position) }
        drawGuides()
    }
}
