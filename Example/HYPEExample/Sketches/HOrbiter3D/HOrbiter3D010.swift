import HYPE_Swift

/// Orbits that shiver.
final class HOrbiter3D010: ExampleSketch {
    private let numAssets = 100
    private let d1 = HSphere(radius: 280)
    private var spheres: [HSphere] = []
    private var orbiters: [HOrbiter3D] = []
    private let colors = HColorPool(
        hex: 0x333333, 0x494949, 0x5F5F5F, 0x707070, 0x7D7D7D, 0x888888, 0x949494, 0xA2A2A2, 0xB1B1B1, 0xC3C3C3,
        0xD6D6D6, 0xEBEBEB, 0xFFFFFF
    )

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0x666666)
        d1.position = [centerX, centerY, 0]
        for _ in 0..<numAssets {
            let ranSize = 14 + (Int.random(in: 0..<3) * 10)
            let sphere = HSphere(radius: Float(ranSize))
            sphere.stroke = nil
            sphere.fill = colors.randomColor()
            let orbiter = HOrbiter3D(
                center: [centerX, centerY, 0], radius: 273, speed: Float.random(in: -1.5..<1.5),
                orbitSpeed: Float.random(in: -0.5..<0.5), angle: Float(Int.random(in: 0..<360)),
                orbitAngle: Float(Int.random(in: 0..<360))
            )
            spheres.append(sphere)
            orbiters.append(orbiter)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.pointLight(HColor(hex: 0x640000), at: [centerX, height, 280])
        g.pointLight(HColor(hex: 0x339999), at: [centerX, -70, 210])
        g.pointLight(HColor(hex: 0xCCCCCC), at: [centerX, centerY - 70, 700])
        g.sphereDetail = 20
        d1.draw(in: g)
        for i in 0..<numAssets {
            orbiters[i].radius = Float(Int.random(in: 266..<308))
            orbiters[i].run()
            spheres[i].position = orbiters[i].position
            spheres[i].draw(in: g)
        }
        drawGuides()
    }
}
