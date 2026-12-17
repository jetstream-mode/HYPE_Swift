import HYPE_Swift

/// Children that take their parent's style.
final class Basics004: ExampleSketch {
    private let d1 = HPath()
    private let d2 = HEllipse(radius: 35)
    private let d3 = HEllipse(radius: 35)
    private let grp = HGroup(width: 70, height: 70)
    private let d4 = HText("stylesChildren(true)", size: 18)
    private let d5 = HText("stylesChildren(false)", size: 18)
    private let d6 = HText("HGroup default", size: 18)

    override func setup() {
        d1.vertices.append(HPath.Vertex([0, 0]))
        d1.vertices.append(HPath.Vertex([0, 1]))
        d1.vertices.append(HPath.Vertex([1, 0]))
        d1.vertices.append(HPath.Vertex([1, 1]))
        d1.resize(to: 70)
        d2.anchor = .center
        d2.position = [centerX - 270, centerY, 0]
        let child1 = d2.add(d1.copy())
        child1.anchor = .bottomRight
        child1.place(at: .topLeft)
        let child2 = d2.add(d1.copy())
        child2.anchor = .bottomLeft
        child2.place(at: .topRight)
        let child3 = d2.add(d1.copy())
        child3.anchor = .topLeft
        child3.place(at: .bottomRight)
        let child4 = d2.add(d1.copy())
        child4.anchor = .topRight
        child4.place(at: .bottomLeft)
        d3.anchor = .center
        d3.position = [centerX, centerY, 0]
        let child5 = d3.add(d1.copy())
        child5.anchor = .bottomRight
        child5.place(at: .topLeft)
        let child6 = d3.add(d1.copy())
        child6.anchor = .bottomLeft
        child6.place(at: .topRight)
        let child7 = d3.add(d1.copy())
        child7.anchor = .topLeft
        child7.place(at: .bottomRight)
        let child8 = d3.add(d1.copy())
        child8.anchor = .topRight
        child8.place(at: .bottomLeft)
        grp.anchor = .center
        grp.position = [centerX + 270, centerY, 0]
        let child9 = grp.add(d1.copy())
        child9.anchor = .bottomRight
        child9.place(at: .topLeft)
        let child10 = grp.add(d1.copy())
        child10.anchor = .bottomLeft
        child10.place(at: .topRight)
        let child11 = grp.add(d1.copy())
        child11.anchor = .topLeft
        child11.place(at: .bottomRight)
        let child12 = grp.add(d1.copy())
        child12.anchor = .topRight
        child12.place(at: .bottomLeft)
        d2.stylesChildren = true
        d2.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d2.fill = HColor(hex: 0x333333)
        d3.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        d3.fill = HColor(hex: 0x333333)
        grp.stroke = HStroke(HColor(hex: 0xFF3300), width: 4)
        grp.fill = HColor(hex: 0x333333)
        d4.fill = HColor(hex: 0x999999)
        d4.anchor = .top
        d4.position = [centerX - 270, height * 3 / 4, 0]
        d5.fill = HColor(hex: 0x999999)
        d5.anchor = .top
        d5.position = [centerX, height * 3 / 4, 0]
        d6.fill = HColor(hex: 0x999999)
        d6.anchor = .top
        d6.position = [centerX + 270, height * 3 / 4, 0]
    }

    override func draw() {
        g.background(backgroundColor)
        for shape in [d2, d3, grp, d4, d5, d6] { shape.draw(in: g) }
        drawGuides()
    }
}
