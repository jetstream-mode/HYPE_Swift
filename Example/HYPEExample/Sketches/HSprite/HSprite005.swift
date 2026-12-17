import HYPE_Swift

/// Sprites around a sphere.
final class HSprite005: ExampleSketch {
    private var textures: [HBitmap] = []
    private let numAssets = 360
    private var sprites: [HSprite] = []
    private let spriteSize: Float = 100
    private var orbiters: [HOrbiter3D] = []
    private var oscSs: [HOscillator] = []
    private var oscRs: [HOscillator] = []
    private let colors = HColorPool(
        hex: 0xFFFFFF, 0xF7F7F7, 0xECECEC, 0xCCCCCC, 0x999999, 0x666666, 0x4D4D4D, 0x333333, 0xFF3300, 0xFF6600
    )

    override func setup() {
        for i in 0..<3 {
            textures.append(bitmap("HSprite_tex\(i + 1).png"))
        }
        for i in 0..<numAssets {
            let sprite = HSprite(size: spriteSize, texture: textures[Int.random(in: 0..<3)])
            sprite.anchor = .center
            sprite.stroke = nil
            sprite.fill = colors[i % colors.colors.count]
            sprite.position = .zero
            let orbiter = HOrbiter3D(
                center: [centerX, centerY, 0], radius: 300, speed: 0.5, orbitSpeed: 0.5, angle: Float((i + 1) * 3),
                orbitAngle: Float((i + 1) * 2)
            )
            let oscS = HOscillator(from: 0.1, to: 1, speed: 0.1, frequency: 10, step: Float(i) * 0.6)
            let oscR = HOscillator(from: -180, to: 180, speed: 0.1, frequency: 10, step: Float(i) * 0.3)
            sprites.append(sprite)
            orbiters.append(orbiter)
            oscSs.append(oscS)
            oscRs.append(oscR)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        for i in 0..<numAssets {
            orbiters[i].run()
            oscSs[i].run()
            oscRs[i].run()
            sprites[i].position = orbiters[i].position
            sprites[i].rotation.z = oscRs[i].value
            sprites[i].resize(to: spriteSize)
            sprites[i].scale(by: oscSs[i].value)
            sprites[i].draw(in: g)
        }
        drawGuides()
    }
}
