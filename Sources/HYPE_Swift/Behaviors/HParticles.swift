/// Sends drawables out from a point in all directions. At the end of its life, each starts over.
public final class HParticles: HBehavior {
    /// Where they come from. Those on their way do not move along when it changes.
    public var position: HVector
    /// The shortest and longest life, in frames.
    public var life: ClosedRange<Float>
    /// How far they go every frame, at most.
    public var speed: Float
    /// How much life every frame costs.
    public var decay: Float
    /// Whether they get see-through as they get older.
    public var fades: Bool

    private struct Particle {
        var target: HDrawable
        var movement: HVector
        var life: Float
    }
    private var particles: [Particle] = []

    public init(position: HVector, life: ClosedRange<Float> = 10...100, speed: Float = 1, decay: Float = 1, fades: Bool = false) {
        self.position = position
        self.life = life
        self.speed = speed
        self.decay = decay
        self.fades = fades
    }

    /// Adds a drawable, and moves it to ``position``.
    public func addTarget(_ target: HDrawable) {
        target.position = position
        func component() -> Float { .random(in: -1...1) }
        particles.append(Particle(
            target: target, movement: [component(), component(), component()], life: .random(in: 0...max(life.upperBound - 1, 0))
        ))
    }

    public func removeTarget(_ target: HDrawable) {
        particles.removeAll { $0.target === target }
    }

    public func run() {
        for index in particles.indices {
            let target = particles[index].target
            target.position += particles[index].movement * speed
            particles[index].life -= decay
            if particles[index].life <= 0 {
                target.position = position
                particles[index].life = .random(in: life.lowerBound...max(life.upperBound - 1, life.lowerBound))
            }
            if fades {
                let length = max(life.upperBound - life.lowerBound, 1)
                target.alpha = min(max((particles[index].life - life.lowerBound) / length, 0), 1)
            }
        }
    }
}
