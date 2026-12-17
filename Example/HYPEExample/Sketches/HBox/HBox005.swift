import HYPE_Swift

/// Two sides of their own.
final class HBox005: ExampleSketch {
    private let d1 = HBox(size: 250)

    override func setup() {
        d1.stroke = HStroke(.black)
        d1.fill = .white
        d1.position = [centerX, centerY, 0]
        d1.textures = HBox.Textures(bitmap("HBox_tex_00.png"))
        d1.textures[.left] = bitmap("HBox_OrganizedDisruption_1_5.png")
        d1.textures[.right] = bitmap("HBox_OrganizedDisruption_4_7.png")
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
