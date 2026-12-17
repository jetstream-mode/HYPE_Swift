import HYPE_Swift

/// Images and colored lights.
final class HBox006: ExampleSketch {
    private let d1 = HBox(size: 250)

    override func setup() {
        d1.stroke = nil
        d1.fill = .white
        d1.position = [centerX, centerY, 0]
        d1.textures[.front] = bitmap("HBox_tex_01.png")
        d1.textures[.back] = bitmap("HBox_tex_02.png")
        d1.textures[.top] = bitmap("HBox_tex_03.png")
        d1.textures[.bottom] = bitmap("HBox_tex_04.png")
        d1.textures[.left] = bitmap("HBox_tex_05.png")
        d1.textures[.right] = bitmap("HBox_tex_06.png")
    }

    override func draw() {
        g.background(backgroundColor)
        g.depthMode = .sorted
        g.pointLight(HColor(hex: 0xFF3300), at: [0, height / 2, 300])
        g.pointLight(HColor(hex: 0x0095A8), at: [width, height / 2, 300])
        g.pointLight(HColor(hex: 0xFFCC00), at: [width / 2, height / 2, 400])
        d1.rotation.y = HMath.map(touchLocation.x, from: 0, width, to: -180, 180)
        d1.rotation.x = HMath.map(touchLocation.y, from: 0, height, to: -180, 180)
        d1.draw(in: g)
        drawGuides()
    }
}
