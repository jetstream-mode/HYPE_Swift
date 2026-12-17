import HYPE_Swift

/// Planets and moons.
final class HOrbiter006: ExampleSketch {
    private let sun = HEllipse(radius: 35)
    private let numPlanets = 3
    private var planets: [HEllipse] = []
    private var orbPlanets: [HOrbiter] = []
    private let numMoons = 6
    private var moons: [HEllipse] = []
    private var orbMoons: [HOrbiter] = []

    override func setup() {
        sun.stroke = nil
        sun.fill = HColor(hex: 0xFF6600)
        sun.anchor = .center
        sun.position = [centerX, centerY, 0]
        var m = 0
        for i in 0..<numPlanets {
            let planet = HEllipse(radius: 14)
            planet.stroke = nil
            planet.fill = HColor(hex: 0xECECEC)
            planet.anchor = .center
            let orbPlanet = HOrbiter(
                center: [centerX, centerY, 0], radius: Float(140 + (i * 120)), speed: 0.8 / Float(i + 1),
                angle: Float(i * 120)
            )
            for j in 0...i {
                let moon = HEllipse(radius: 5)
                moon.stroke = nil
                moon.fill = HColor(hex: 0x0095A8)
                moon.anchor = .center
                let orbMoon = HOrbiter(
                    radius: Float(30 + (j * 14)), speed: Float(4 - j), angle: Float(j * 90), parent: orbPlanet
                )
                m += 1
                moons.append(moon)
                orbMoons.append(orbMoon)
            }
            planets.append(planet)
            orbPlanets.append(orbPlanet)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        sun.draw(in: g)
        for i in 0..<numPlanets {
            orbPlanets[i].run()
            planets[i].position = orbPlanets[i].position
            planets[i].draw(in: g)
            g.ellipse(
                center: [centerX, centerY, 0], width: orbPlanets[i].radius * 2, height: orbPlanets[i].radius * 2,
                fill: nil, stroke: HStroke(HColor(hex: 0x4D4D4D))
            )
        }
        for i in 0..<numMoons {
            orbMoons[i].run()
            moons[i].position = orbMoons[i].position
            moons[i].draw(in: g)
        }
        drawGuides()
    }
}
