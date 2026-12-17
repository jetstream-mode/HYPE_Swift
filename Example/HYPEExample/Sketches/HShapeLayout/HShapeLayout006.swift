import HYPE_Swift

/// Marks that come and go on a map.
final class HShapeLayout006: ExampleSketch {
    /// A mark that grows, stays for nine seconds and shrinks again.
    @MainActor
    private final class Blip {
        enum State { case waiting, growing, holding, shrinking }

        var state = State.waiting
        let ring = HEllipse()
        let dot = HRect(cornerRadius: 7)
        let arcs: HShape
        var ringSize: Float = 0
        var dotSize: Float = 0
        var arcsSize: Float = 0
        let ringTween = HTween()
        let dotTween = HTween()
        let arcsTween = HTween()
        let rotator = HRotate()
        let timer = HTimer(seconds: 9)

        init(arcs: HShape) {
            self.arcs = arcs
            for shape in [ring, dot] {
                shape.stroke = nil
                shape.anchor = .center
            }
            dot.rotation.z = 45
            arcs.anchor = .center
        }
    }

    private lazy var hitShape = HImage(bitmap("HShapeLayout_theAmericas.png"))
    private lazy var layout = HShapeLayout(hitShape)
    private let colors = HColorPool(hex: 0xCCE70B, 0x80C41C, 0x40A629, 0x237D26, 0xFF3300, 0xFF6600)
    private let trigger = HRandomTrigger(chance: 1 / 40)
    private var blips: [Blip] = []

    override func setup() {
        hitShape.resize(width: width, height: height)
        blips = (0..<40).map { _ in Blip(arcs: HShape(svg("HShapeLayout_arc\(Int.random(in: 1...3)).svg"))) }
    }

    override func draw() {
        g.background(backgroundColor)
        hitShape.draw(in: g)
        trigger.run()
        if trigger.hasFired { startBlip() }
        for blip in blips where blip.state != .waiting { run(blip) }
        drawGuides()
    }

    private func startBlip() {
        guard let blip = blips.first(where: { $0.state == .waiting }), let point = layout.next() else { return }
        let size = Float(7 + Int.random(in: 0..<5) * 4)
        blip.dotSize = size
        blip.ringSize = (size * 1.5 + Float(Int.random(in: 0..<5) * 7)) * 2
        blip.arcsSize = 42 * (0.5 + Float(Int.random(in: 0..<3)) * 0.25)
        blip.ring.fill = colors.randomColor().opacity(126 / 255)
        blip.dot.fill = colors.randomColor().opacity(200 / 255)
        for shape in [blip.ring, blip.dot, blip.arcs] { shape.position = point }
        blip.rotator.speed.z = Float([-5, -4, -3, -2, -1, 1, 2, 3, 4, 5].randomElement()!)
        start(blip, from: 0, to: 1, springs: [0.8, 0.9, 0.5])
        blip.state = .growing
    }

    private func start(_ blip: Blip, from: Float, to: Float, springs: [Float]) {
        let tweens = [blip.ringTween, blip.dotTween, blip.arcsTween]
        for (i, ease) in [0.03, 0.035, 0.1].enumerated() {
            tweens[i].ease = Float(ease)
            tweens[i].spring = springs[i]
            tweens[i].restart(from: from, to: to)
        }
    }

    private func run(_ blip: Blip) {
        for tween in [blip.ringTween, blip.dotTween, blip.arcsTween] where !tween.isDone { tween.run() }
        blip.rotator.run()
        blip.ring.resize(to: blip.ringSize * blip.ringTween.value)
        blip.dot.resize(to: blip.dotSize * blip.dotTween.value)
        blip.arcs.resize(to: blip.arcsSize * blip.arcsTween.value)
        blip.arcs.rotation.z = blip.rotator.rotation.z
        for shape in [blip.ring, blip.dot, blip.arcs] { shape.draw(in: g) }

        switch blip.state {
        case .growing where blip.ringTween.isDone:
            blip.timer.restart()
            blip.state = .holding
        case .holding:
            blip.timer.run()
            if blip.timer.hasFired {
                start(blip, from: 1, to: 0, springs: [0.5, 0.55, 0.5])
                blip.state = .shrinking
            }
        case .shrinking where blip.ringTween.isDone:
            blip.state = .waiting
        default:
            break
        }
    }
}
