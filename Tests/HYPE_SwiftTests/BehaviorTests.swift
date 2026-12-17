import Foundation
import Testing
@testable import HYPE_Swift

private func near(_ a: HVector, _ b: HVector, within tolerance: Float = 0.01) -> Bool {
    let d = a - b
    return (d * d).sum().squareRoot() <= tolerance
}

@MainActor
struct BehaviorTests {
    @Test func followReachesItsGoal() {
        let follow = HFollow(ease: 0.2, goal: [100, 50, 0])
        for _ in 0..<100 { follow.run() }
        #expect(near(follow.position, [100, 50, 0], within: 0.1))
    }

    @Test func followMovesItsTarget() {
        let rect = HRect()
        let follow = HFollow(ease: 0.5)
        follow.target = rect
        follow.goal = [10, 0, 0]
        follow.run()
        #expect(near(rect.position, [5, 0, 0]))
    }

    @Test func orbiterStaysOnItsCircle() {
        let orbiter = HOrbiter(center: [10, 20, 0], radius: 50, speed: 7)
        for _ in 0..<30 {
            orbiter.run()
            let offset = orbiter.position - [10, 20, 0]
            #expect(abs((offset * offset).sum().squareRoot() - 50) < 0.01)
        }
    }

    @Test func orbitersRunTheirParentsOnceAFrame() {
        let alone = HOrbiter(radius: 100, speed: 5)
        let parent = HOrbiter(radius: 100, speed: 5)
        let moons = [HOrbiter(radius: 10, parent: parent), HOrbiter(radius: 20, speed: 3, parent: parent)]
        for _ in 0..<10 {
            alone.run()
            moons.forEach { $0.run() }
        }
        #expect(near(parent.position, alone.position))
        let offset = moons[1].position - parent.position
        #expect(abs((offset * offset).sum().squareRoot() - 20) < 0.01)
    }

    @Test func oscillatorStaysInRangeAndReachesBothEnds() {
        for waveform in [HOscillator.Waveform.sine, .square, .triangle, .saw, .ease] {
            let oscillator = HOscillator(from: -10, to: 30, waveform: waveform)
            let values = (0..<720).map { _ in oscillator.run(); return oscillator.value }
            #expect(values.min()! >= -10.01 && values.max()! <= 30.01, "\(waveform)")
            #expect(values.min()! < -9 && values.max()! > 29, "\(waveform)")
        }
    }

    @Test func oscillatorWritesItsProperty() {
        let rect = HRect()
        let oscillator = HOscillator(from: 100, to: 200, waveform: .square)
        oscillator.target = rect
        oscillator.property = .x
        oscillator.run()
        #expect(rect.position.x == oscillator.value)
    }

    @Test func rotateAddsItsSpeed() {
        let rect = HRect()
        let rotate = HRotate(z: 3, target: rect)
        for _ in 0..<10 { rotate.run() }
        #expect(abs(rect.rotation.z - 30) < 0.001)
    }

    @Test func timerFiresEveryInterval() {
        let timer = HTimer(frames: 10, cycles: 2)
        var fired: [Int] = []
        for frame in 0..<50 {
            timer.run()
            if timer.hasFired { fired.append(frame) }
        }
        #expect(fired == [10, 20])
        #expect(timer.isDone)
    }

    @Test func tweenArrivesAndReports() {
        let tween = HTween(from: 0, to: 100, ease: 0.2)
        var finished = 0
        tween.onFinish = { finished += 1 }
        for _ in 0..<500 { tween.run() }
        #expect(tween.isDone)
        #expect(tween.value == 100)
        #expect(finished == 1)
        tween.restart(from: 5, to: 6)
        #expect(!tween.isDone)
    }

    @Test func tweenGoesAroundThroughItsPoints() {
        let points: [HVector] = [.zero, [100, 0, 0], [100, 100, 0]]
        let tween = HTween(through: points, ease: 0.2)
        var visited: [HVector] = []
        tween.onFinish = { visited.append(tween.values) }
        for _ in 0..<300 { tween.run() }
        #expect(Array(visited.prefix(4)) == [points[1], points[2], points[0], points[1]])
        #expect(!tween.isDone)
    }

    @Test func launchLandsOnTheGoal() {
        let velocity = HVelocity(position: [0, 800, 0], acceleration: HVelocity.vector(0.3, degrees: 90))
        velocity.launch(to: [300, 100, 0], frames: 60)
        for _ in 0..<60 { velocity.run() }
        #expect(near(velocity.position, [300, 100, 0], within: 0.1))
    }

    @Test func swarmTurnsTowardTheNearestGoal() {
        let rect = HRect()
        let swarm = HSwarm(goals: [[500, 0, 0], [0, -5000, 0]], speed: 5)
        swarm.addTarget(rect)
        for _ in 0..<50 { swarm.run() }
        #expect(rect.position.x > 200)
        swarm.removeTarget(rect)
        let before = rect.position
        swarm.run()
        #expect(rect.position == before)
    }

    @Test func proximityGrowsNearby() {
        let proximity = HProximity(minimum: 10, maximum: 90, radius: 100, spring: 0, ease: 1)
        proximity.run(from: .zero, to: [500, 0, 0])
        #expect(abs(proximity.values.x - 10) < 0.01)
        proximity.run(from: .zero, to: .zero)
        #expect(abs(proximity.values.x - 90) < 0.01)
    }

    @Test func noiseLoopClosesAndRepeatsWithItsSeed() {
        let loop = HNoiseLoop(from: 0, to: 1, loopLength: 1, noise: HNoise(seed: 1))
        loop.offset = [10, 10]
        let values = (0..<61).map { _ in loop.run(); return loop.value }
        #expect(abs(values[0] - values[60]) < 0.001)
        #expect(Set(values).count > 10)
        #expect(HNoise(seed: 5).value(1.3, 2.7) == HNoise(seed: 5).value(1.3, 2.7))
        #expect(HNoise(seed: 5).value(1.3, 2.7) != HNoise(seed: 6).value(1.3, 2.7))
    }

    @Test func magneticFieldPointsAwayFromPositivePoles() {
        let field = HMagneticField(poles: [HMagneticField.Pole(x: 100, y: 100, polarity: 1)])
        #expect(abs(field.rotation(at: [200, 100, 0])) < 0.01)
        field.poles[0].polarity = -1
        #expect(abs(abs(field.rotation(at: [200, 100, 0])) - 180) < 0.01)
        #expect(field.force(at: [100, 100, 0]) == .zero)
    }

    @Test func particlesFadeOnlyWhenAsked() {
        for fades in [true, false] {
            let particles = HParticles(position: .zero, life: 10...50, fades: fades)
            let rects = (0..<20).map { _ in HRect() }
            rects.forEach { particles.addTarget($0) }
            for _ in 0..<5 { particles.run() }
            #expect(rects.contains { $0.alpha < 1 } == fades)
        }
    }

    @Test func triggerFiresAboutAsOftenAsItsChance() {
        let trigger = HRandomTrigger(chance: 0.25)
        let count = (0..<4000).filter { _ in trigger.run(); return trigger.hasFired }.count
        #expect((800...1200).contains(count))
    }
}

@MainActor
struct ColoristTests {
    @Test func poolKeepsToItsColorsAndWeights() {
        var pool = HColorPool(hex: 0xFF0000)
        pool.add(.blue, count: 3)
        #expect(pool.colors.count == 4)
        #expect((0..<100).allSatisfy { _ in pool.colors.contains(pool.randomColor()) })
        #expect(pool.color(seed: 42) == pool.color(seed: 42))
    }

    @Test func groupGoesAround() {
        var group = HGroupColorPool([HColorPool(hex: 0xFF0000), HColorPool(hex: 0x00FF00)])
        #expect(group.next().colors == HColorPool(hex: 0x00FF00).colors)
        #expect(group.next().colors == HColorPool(hex: 0xFF0000).colors)
        #expect(group.previous().colors == HColorPool(hex: 0x00FF00).colors)
    }

    @Test func partsDecideWhatIsColored() {
        let rect = HRect()
        rect.fill = .white
        rect.stroke = HStroke(.black, width: 3)
        HColorPool(hex: 0xFF0000, parts: .fill).apply(to: rect)
        #expect(rect.fill == .red)
        #expect(rect.stroke?.color == .black)
        HColorPool(hex: 0x0000FF, parts: .stroke).apply(to: rect)
        #expect(rect.fill == .red)
        #expect(rect.stroke?.color == .blue)
        #expect(rect.stroke?.width == 3)
    }

    @Test func pixelColoristReadsTheImage() {
        let bitmap = HBitmap(width: 10, height: 10) { x, _ in x < 5 ? .red : .blue }
        let colorist = HPixelColorist(bitmap)
        #expect(colorist.color(at: [2, 5, 0]) == .red)
        #expect(colorist.color(at: [8, 5, 0]) == .blue)
    }

    @Test func hueMakesTheRightColors() {
        for (hue, color) in [(0, HColor.red), (1 / 3, .green), (2 / 3, .blue), (1, .red)] as [(Float, HColor)] {
            let made = HColor(hue: hue, saturation: 1, brightness: 1)
            #expect(abs(made.red - color.red) + abs(made.green - color.green) + abs(made.blue - color.blue) < 0.001)
        }
        #expect(HColor(hue: 0.4, saturation: 0, brightness: 0.5) == HColor(gray: 0.5))
    }
}
