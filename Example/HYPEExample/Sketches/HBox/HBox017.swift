import Foundation
import HYPE_Swift

/// A camera circling the boxes.
final class HBox017: ExampleSketch {
    private let numAssets = 100
    private var boxes: [HBox] = []
    private var oscZs: [HOscillator] = []
    private var oscRXs: [HOscillator] = []
    private var oscRYs: [HOscillator] = []
    private var oscRZs: [HOscillator] = []
    private let layout = HGridLayout(columns: 10, start: [-180, -180, 0], spacing: [140, 140, 0])
    private let orbitRadius: Float = 1400

    override func setup() {
        for i in 0..<numAssets {
            let point = layout.point(at: i)
            let size = 35 + (Int.random(in: 0..<3) * 70)
            let z = Int.random(in: -400..<0)
            let oscZ = HOscillator(from: -300, to: 300, frequency: 3, step: Float(i * 2))
            oscZ.relativeValue = HVector(repeating: Float(z))
            let oscRX = HOscillator(from: -180, to: 180, speed: 0.1, frequency: 5, step: Float(i))
            let oscRY = HOscillator(from: -360, to: 360, speed: 0.1, frequency: 5, step: Float(i))
            let oscRZ = HOscillator(from: -90, to: 90, speed: 0.1, frequency: 5, step: Float(i))
            let box = HBox(size: Float(size))
            box.stroke = nil
            box.position = [point.x, point.y, Float(z)]
            oscZs.append(oscZ)
            oscRXs.append(oscRX)
            oscRYs.append(oscRY)
            oscRZs.append(oscRZ)
            boxes.append(box)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        g.pointLight(HColor(hex: 0xFF3300), at: [0, centerY, -300])
        g.pointLight(HColor(hex: 0x0095A8), at: [width, centerY, -300])
        g.pointLight(HColor(hex: 0xFFCC00), at: [centerX, centerY, -400])
        let x = cos(Float(frameCount) * .pi / 180) * orbitRadius
        let z = sin(Float(frameCount) * .pi / 180) * orbitRadius
        g.camera(eye: [x, 0, z], center: [centerX, centerY, 0], up: [0, -1, 0])
        for i in 0..<numAssets {
            oscZs[i].run()
            oscRXs[i].run()
            oscRYs[i].run()
            oscRZs[i].run()
            boxes[i].position.z = oscZs[i].value
            boxes[i].rotation.x = oscRXs[i].value
            boxes[i].rotation.y = oscRYs[i].value
            boxes[i].rotation.z = oscRZs[i].value
            boxes[i].draw(in: g)
        }
        g.resetCamera()
        drawGuides()
    }
}
