import HYPE_Swift

/// Children that turn along.
final class HRotate004: ExampleSketch {
    private let d1 = HRect(size: 28, cornerRadius: 3)
    private let d2 = HRect(size: 70, cornerRadius: 6)
    private let d3 = HRect(size: 70, cornerRadius: 6)
    private let grp1 = HGroup(width: 70, height: 70)
    private let grp2 = HGroup(width: 70, height: 70)
    private let r1 = HRotate(z: 1)

    override func setup() {
        d1.stroke = nil
        d1.anchor = .center
        d2.stroke = nil
        d2.fill = HColor(hex: 0x00616F)
        d2.anchor = .center
        d2.position = [width / 5, centerY, 0]
        let child1 = d2.add(d1.copy())
        child1.fill = HColor(hex: 0xFF3300)
        child1.place(at: .topLeft)
        let child2 = d2.add(d1.copy())
        child2.fill = HColor(hex: 0xFF3300)
        child2.place(at: .bottomRight)
        d3.stroke = nil
        d3.fill = HColor(hex: 0x0095A8)
        d3.anchor = .center
        d3.position = [width * 2 / 5, centerY, 0]
        let child3 = d3.add(d1.copy())
        child3.fill = HColor(hex: 0xFF6600)
        child3.place(at: .topLeft)
        let child4 = d3.add(d1.copy())
        child4.fill = HColor(hex: 0xFF6600)
        child4.place(at: .bottomRight)
        grp1.anchor = .center
        grp1.position = [width * 3 / 5, centerY, 0]
        let child5 = grp1.add(d1.copy())
        child5.fill = HColor(hex: 0xFF9900)
        child5.place(at: .topLeft)
        let child6 = grp1.add(d1.copy())
        child6.fill = HColor(hex: 0xFF9900)
        child6.place(at: .bottomRight)
        grp2.anchor = .center
        grp2.position = [width * 4 / 5, centerY, 0]
        let child7 = grp2.add(d1.copy())
        child7.fill = HColor(hex: 0xFFCC00)
        child7.place(at: .topLeft)
        let child8 = grp2.add(d1.copy())
        child8.fill = HColor(hex: 0xFFCC00)
        child8.place(at: .bottomRight)
        d3.rotatesChildren = true
        grp2.rotatesChildren = true
    }

    override func draw() {
        g.background(backgroundColor)
        r1.run()
        d2.rotation.z = r1.rotation.z
        d2.draw(in: g)
        d3.rotation.z = r1.rotation.z
        d3.draw(in: g)
        grp1.rotation.z = r1.rotation.z
        grp1.draw(in: g)
        grp2.rotation.z = r1.rotation.z
        grp2.draw(in: g)
        drawGuides()
    }
}
