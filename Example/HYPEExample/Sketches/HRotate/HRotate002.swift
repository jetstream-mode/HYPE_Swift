import HYPE_Swift

/// Two cogs.
final class HRotate002: ExampleSketch {
    private lazy var d1 = HShape(svg("HRotate_cog_sm.svg"))
    private lazy var d2 = HShape(svg("HRotate_cog_lg.svg"))
    private let r1 = HRotate(z: -0.5)
    private let r2 = HRotate(z: 0.3333)

    override func setup() {
        d1.overridesStyle = true
        d1.scale(by: 1.4)
        d1.fill = HColor(hex: 0xFF3300)
        d1.anchor = .center
        d1.position = [312, 578, 0]
        d2.overridesStyle = true
        d2.scale(by: 1.4)
        d2.fill = HColor(hex: 0xFF6600)
        d2.anchor = .center
        d2.position = [966, 364, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        r1.run()
        d1.rotation.z = r1.rotation.z
        d1.draw(in: g)
        r2.run()
        d2.rotation.z = r2.rotation.z
        d2.draw(in: g)
        drawGuides()
    }
}
