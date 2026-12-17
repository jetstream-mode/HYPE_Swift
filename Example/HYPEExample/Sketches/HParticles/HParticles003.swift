import HYPE_Swift

/// Particles at your finger: drag.
final class HParticles003: ExampleSketch {
    private let numAssets = 400
    private var sprites: [HSprite] = []
    private lazy var particles = HParticles(
        position: [centerX, centerY, 0], life: 10...100, speed: 4.2, decay: 1, fades: true
    )

    override func setup() {
        particles.position = [centerX, centerY, 0]
        for _ in 0..<numAssets {
            let sprite = HSprite(size: 7)
            sprite.stroke = nil
            sprite.fill = .white
            sprite.anchor = .center
            sprite.rotation.z = 45
            particles.addTarget(sprite)
            sprites.append(sprite)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        particles.run()
        sprites.forEach { $0.draw(in: g) }
        particles.position = touchLocation
        drawGuides()
    }
}
