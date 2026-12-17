import Foundation
import HYPE_Swift

/// Shows the noise that a loop goes through, and the circle it walks there.
@MainActor
struct NoiseMap {
    private let bitmap: HBitmap
    private let origin: HVector = [10, 10, 0]
    private let size: Float = 250
    /// The circle, in points on the map.
    private let radiusX: Float
    private let radiusY: Float

    init(of loop: HNoiseLoop) {
        let size = size
        let radius = loop.detail * loop.radius
        let span = max(radius.x, radius.y) * 1.25
        let (noise, offset) = (loop.noise, loop.offset)
        bitmap = HBitmap(width: Int(size), height: Int(size)) { x, y in
            HColor(gray: noise.value(
                offset.x + HMath.map(Float(x), from: 0, size, to: -span, span),
                offset.y + HMath.map(Float(y), from: 0, size, to: -span, span)
            ))
        }
        radiusX = radius.x / span * size / 2
        radiusY = radius.y / span * size / 2
    }

    /// Draws the map with a dot for every step, the first one in red.
    func draw(in g: HGraphics, steps: Int, degrees: Float = 0, showsHand: Bool = false) {
        g.depthMode = .drawingOrder
        g.image(bitmap, x: origin.x, y: origin.y)
        g.rect(
            x: origin.x, y: origin.y, width: size, height: size, fill: nil, stroke: HStroke(HColor(hex: 0x666666))
        )
        let center = origin + [size / 2, size / 2, 0]
        for i in (0..<steps).reversed() {
            let angle = (Float(i) * 360 / Float(steps) + degrees) * .pi / 180
            let point = center + [cos(angle) * radiusX, sin(angle) * radiusY, 0]
            let color = HColor(hex: i == 0 ? 0xFF3300 : 0x0095A8)
            if i == 0 && showsHand { g.line(from: center, to: point, stroke: HStroke(color)) }
            g.ellipse(center: point, width: i == 0 ? 9 : 4, height: i == 0 ? 9 : 4, fill: color, stroke: nil)
        }
        g.depthMode = .nearest
    }
}
