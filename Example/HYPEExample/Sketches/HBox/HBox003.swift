import HYPE_Swift

/// The same image on all sides.
final class HBox003: ExampleSketch {
    private let d1 = HBox(size: 250)

    override func setup() {
        d1.stroke = HStroke(.black)
        d1.fill = .white
        d1.position = [centerX, centerY, 0]
        d1.textures = HBox.Textures(bitmap("HBox_tex_00.png"))
    }

    override func draw() {
        g.background(backgroundColor)
        g.depthMode = .sorted
        g.lights()
        d1.rotation.y = HMath.map(touchLocation.x, from: 0, width, to: -180, 180)
        d1.rotation.x = HMath.map(touchLocation.y, from: 0, height, to: -180, 180)
        d1.draw(in: g)
        drawGuides()
    }
}
