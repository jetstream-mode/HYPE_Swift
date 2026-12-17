import Foundation

/// Makes drawables fly toward goals like a swarm. Each heads for the goal nearest to it.
public final class HSwarm: HBehavior {
    /// Where to go. Update them every frame to follow things that move.
    public var goals: [HVector]
    /// Where to go without any goals.
    public var idleGoal: HVector = .zero
    /// How far to fly every frame.
    public var speed: Float
    /// How sharply they can turn: 1 is at once, and small values make wide curves.
    public var turnEase: Float
    /// How far they can stray from their course, in degrees.
    public var twitch: Float
    public var noise = HNoise.shared
    public private(set) var targets: [HDrawable] = []

    private var frame: Float = 0

    public init(goals: [HVector] = [], speed: Float = 1, turnEase: Float = 1, twitch: Float = 0) {
        self.goals = goals
        self.speed = speed
        self.turnEase = turnEase
        self.twitch = twitch
    }

    public func addTarget(_ target: HDrawable) {
        guard !targets.contains(where: { $0 === target }) else { return }
        targets.append(target)
    }

    public func removeTarget(_ target: HDrawable) {
        targets.removeAll { $0 === target }
    }

    public func run() {
        frame += 1
        for (index, target) in targets.enumerated() {
            let position = target.position
            let goal = goals.min { HMath.flatDistance(position, $0) < HMath.flatDistance(position, $1) } ?? idleGoal
            var heading = target.rotation.z * .pi / 180
            let turn = atan2(goal.y - position.y, goal.x - position.x) - heading
            heading += turnEase * atan2(sin(turn), cos(turn))
            let stray = noise.value(Float(index * targets.count) + frame / 8) * 2 - 1
            heading += stray * twitch * .pi / 180
            target.rotation.z = heading * 180 / .pi
            target.position = [position.x + cos(heading) * speed, position.y + sin(heading) * speed, goal.z]
        }
    }
}
