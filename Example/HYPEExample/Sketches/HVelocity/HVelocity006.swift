import HYPE_Swift

/// Fireworks.
final class HVelocity006: ExampleSketch {
    override var backgroundColor: HColor { HColor(hex: 0x111111) }
    private let numRockets = 6
    private var dRockets: [HEllipse] = []
    private var vRockets: [HVelocity] = []
    private lazy var rocketFrames: [Int] = Array(repeating: 0, count: numRockets)
    private lazy var rocketColor: [HColor] = Array(repeating: .clear, count: numRockets)
    private let flightFrames = 55
    private let trigger = HRandomTrigger(chance: 1 / 30)
    private let sparksEach = 60
    private lazy var numAssets = numRockets * sparksEach
    private var ellipses: [HEllipse] = []
    private var velocities: [HVelocity] = []
    private lazy var dLife: [Float] = Array(repeating: 0, count: numAssets)
    private lazy var dLifeStart: [Float] = Array(repeating: 0, count: numAssets)
    private let gravity: Float = 0.08
    private let colors = HColorPool(hex: 0xFFFFFF, 0xECECEC, 0x0095A8, 0x00616F, 0xFF3300, 0xFF6600, 0xFFCC00)
    private lazy var canvas = HCanvas(width: width, height: height)

    override func setup() {
        canvas.clearsEachFrame = false
        canvas.fade = 12 / 255
        for _ in 0..<numRockets {
            let dRocket = HEllipse(radius: 3)
            dRocket.stroke = nil
            dRocket.fill = HColor(hex: 0xECECEC)
            dRocket.anchor = .center
            dRocket.isHidden = true
            canvas.add(dRocket)
            let vRocket = HVelocity()
            dRockets.append(dRocket)
            vRockets.append(vRocket)
        }
        for _ in 0..<numAssets {
            let ellipse = HEllipse(radius: 3)
            ellipse.stroke = nil
            ellipse.anchor = .center
            ellipse.isHidden = true
            canvas.add(ellipse)
            let velocity = HVelocity()
            ellipses.append(ellipse)
            velocities.append(velocity)
        }
    }

    override func draw() {
        g.background(backgroundColor)
        trigger.run()
        if trigger.hasFired {
            launch()
        }
        for i in 0..<numRockets {
            if rocketFrames[i] == 0 {
                continue
            }
            vRockets[i].run()
            dRockets[i].position = vRockets[i].position
            rocketFrames[i] -= 1
            if rocketFrames[i] == 0 {
                burst(rocket: i)
            }
        }
        for i in 0..<numAssets {
            if dLife[i] <= 0 {
                continue
            }
            velocities[i].run()
            dLife[i] -= 1
            ellipses[i].position = velocities[i].position
            ellipses[i].alpha = dLife[i] / dLifeStart[i]
            if dLife[i] <= 0 {
                ellipses[i].isHidden = true
            }
        }
        canvas.draw(in: g)
    }

    private func launch() {
        for i in 0..<numRockets {
            if rocketFrames[i] == 0 {
                rocketColor[i] = colors.randomColor()
                vRockets[i].position = [Float.random(in: 200..<(width - 200)), height, 0]
                vRockets[i].acceleration = HVelocity.vector(gravity, degrees: 90)
                vRockets[i].launch(
                    to: [Float.random(in: 150..<(width - 150)), Float.random(in: 120..<400), 0], frames: flightFrames
                )
                dRockets[i].position = vRockets[i].position
                dRockets[i].isHidden = false
                rocketFrames[i] = flightFrames
                return
            }
        }
    }

    private func burst(rocket: Int) {
        dRockets[rocket].isHidden = true
        for s in 0..<sparksEach {
            let i = (rocket * sparksEach) + s
            velocities[i].position = vRockets[rocket].position
            velocities[i].velocity = HVelocity.vector(Float.random(in: 0.5..<5), degrees: Float.random(in: 0..<360))
            velocities[i].acceleration = HVelocity.vector(gravity, degrees: 90)
            dLifeStart[i] = Float.random(in: 40..<90)
            dLife[i] = dLifeStart[i]
            ellipses[i].fill = rocketColor[rocket]
            ellipses[i].position = velocities[i].position
            ellipses[i].alpha = 1
            ellipses[i].isHidden = false
        }
    }
}
