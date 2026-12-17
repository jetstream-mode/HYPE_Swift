import Foundation
import HYPE_Swift

/// A box that points where it goes.
final class HOrbiter3D011: ExampleSketch {
    private let d1 = HBox(width: 5, height: 5, depth: 25)
    private lazy var orbiter = HOrbiter3D(center: [centerX, centerY, 0], radius: 350, speed: 1.5, orbitSpeed: 0.2)

    override func setup() {
        d1.stroke = nil
        d1.fill = HColor(hex: 0xFF3300)
    }

    override func draw() {
        g.background(backgroundColor)
        orbiter.run()
        g.sphereDetail = 20
        g.sphere(center: [centerX, centerY, 0], radius: 280, fill: nil, stroke: HStroke(HColor(hex: 0x666666)))

        let step = orbiter.nextPosition - orbiter.position
        let direction = step / (step * step).sum().squareRoot()
        g.lights()
        d1.position = orbiter.position
        d1.rotation.x = atan2(-direction.y, direction.z) * 180 / .pi
        d1.rotation.y = asin(direction.x) * 180 / .pi
        d1.draw(in: g)
        drawGuides()
    }
}
