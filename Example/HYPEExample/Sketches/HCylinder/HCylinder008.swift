import HYPE_Swift

/// Six textures, without perspective.
final class HCylinder008: ExampleSketch {
    private lazy var m = width / 4
    private lazy var d1_1 = HCylinder(width: dSize, height: dSize * 1.75, depth: dSize)
    private lazy var d1_2 = d1_1.copy()
    private lazy var d1_3 = d1_1.copy()
    private lazy var d1_4 = d1_1.copy()
    private lazy var d1_5 = d1_1.copy()
    private lazy var d1_6 = d1_1.copy()
    private let dSize: Float = 150
    private let r1 = HRotate(z: 1)
    private let r2 = HRotate(z: 1)
    private let r3 = HRotate(z: 1)
    private let r4 = HRotate(z: 1)
    private let r5 = HRotate(z: 1)
    private let r6 = HRotate(z: 1)

    override func setup() {
        d1_1.stroke = nil
        d1_1.fill = .white
        d1_1.position = [centerX - m, centerY - m, 0]
        d1_1.texture = bitmap("HCylinder_tex1.png")
        d1_2.texture = bitmap("HCylinder_tex2.png")
        d1_2.position = [centerX, centerY - m, 0]
        d1_3.texture = bitmap("HCylinder_tex3.png")
        d1_3.position = [centerX + m, centerY - m, 0]
        d1_4.texture = bitmap("HCylinder_tex4.png")
        d1_4.position = [centerX - m, centerY + m, 0]
        d1_5.texture = bitmap("HCylinder_tex5.png")
        d1_5.position = [centerX, centerY + m, 0]
        d1_6.texture = bitmap("HCylinder_tex6.png")
        d1_6.position = [centerX + m, centerY + m, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        g.depthMode = .sorted
        g.setPerspective(false)
        g.lights()
        r1.run()
        d1_1.rotation.y = r1.rotation.z
        d1_1.draw(in: g)
        r2.run()
        d1_2.rotation.y = r2.rotation.z
        d1_2.draw(in: g)
        r3.run()
        d1_3.rotation.y = r3.rotation.z
        d1_3.draw(in: g)
        r4.run()
        d1_4.rotation.y = r4.rotation.z
        d1_4.draw(in: g)
        r5.run()
        d1_5.rotation.y = r5.rotation.z
        d1_5.draw(in: g)
        r6.run()
        d1_6.rotation.y = r6.rotation.z
        d1_6.draw(in: g)
        drawGuides()
    }
}
