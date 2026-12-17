import HYPE_Swift

/// Cylinders inside cylinders.
final class HCylinder009: ExampleSketch {
    private lazy var m = width / 4
    private lazy var d0_1 = HCylinder(width: dSize, height: dSize * 1.75, depth: dSize)
    private lazy var d0_2 = d0_1.copy()
    private lazy var d0_3 = d0_1.copy()
    private lazy var d0_4 = d0_1.copy()
    private lazy var d0_5 = d0_1.copy()
    private lazy var d0_6 = d0_1.copy()
    private lazy var d1_1 = d0_1.copy()
    private lazy var d1_2 = d0_2.copy()
    private lazy var d1_3 = d0_3.copy()
    private lazy var d1_4 = d0_4.copy()
    private lazy var d1_5 = d0_5.copy()
    private lazy var d1_6 = d0_6.copy()
    private let dSize: Float = 125
    private let r1 = HRotate(z: 1)

    override func setup() {
        d0_1.stroke = nil
        d0_1.fill = HColor(hex: 0xFF3300)
        d0_1.position = [centerX - m, centerY - m, 0]
        d0_2.position = [centerX, centerY - m, 0]
        d0_3.position = [centerX + m, centerY - m, 0]
        d0_4.position = [centerX - m, centerY + m, 0]
        d0_5.position = [centerX, centerY + m, 0]
        d0_6.position = [centerX + m, centerY + m, 0]
        d1_1.texture = bitmap("HCylinder_tex1.png")
        d1_1.depth = d0_1.depth * 1.2
        d1_1.width = d0_1.width * 1.2
        d1_1.height = d0_1.height * 1.2
        d1_1.fill = .white
        d1_2.texture = bitmap("HCylinder_tex2.png")
        d1_2.depth = d0_2.depth * 1.2
        d1_2.width = d0_2.width * 1.2
        d1_2.height = d0_2.height * 1.2
        d1_2.fill = .white
        d1_3.texture = bitmap("HCylinder_tex3.png")
        d1_3.depth = d0_3.depth * 1.2
        d1_3.width = d0_3.width * 1.2
        d1_3.height = d0_3.height * 1.2
        d1_3.fill = .white
        d1_4.texture = bitmap("HCylinder_tex4.png")
        d1_4.depth = d0_4.depth * 1.2
        d1_4.width = d0_4.width * 1.2
        d1_4.height = d0_4.height * 1.2
        d1_4.fill = .white
        d1_5.texture = bitmap("HCylinder_tex5.png")
        d1_5.depth = d0_5.depth * 1.2
        d1_5.width = d0_5.width * 1.2
        d1_5.height = d0_5.height * 1.2
        d1_5.fill = .white
        d1_6.texture = bitmap("HCylinder_tex6.png")
        d1_6.depth = d0_6.depth * 1.2
        d1_6.width = d0_6.width * 1.2
        d1_6.height = d0_6.height * 1.2
        d1_6.fill = .white
    }

    override func draw() {
        g.background(backgroundColor)
        g.depthMode = .sorted
        g.lights()
        for shape in [d0_1, d0_2, d0_3, d0_4, d0_5, d0_6] { shape.draw(in: g) }
        r1.run()
        d1_1.rotation.y = r1.rotation.z
        d1_1.draw(in: g)
        d1_2.rotation.y = r1.rotation.z
        d1_2.draw(in: g)
        d1_3.rotation.y = r1.rotation.z
        d1_3.draw(in: g)
        d1_4.rotation.y = r1.rotation.z
        d1_4.draw(in: g)
        d1_5.rotation.y = r1.rotation.z
        d1_5.draw(in: g)
        d1_6.rotation.y = r1.rotation.z
        d1_6.draw(in: g)
        drawGuides()
    }
}
