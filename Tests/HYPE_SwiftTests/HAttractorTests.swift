import Testing
@testable import HYPE_Swift

struct HAttractorTests {
    private func rect(_ x: Float, _ y: Float, _ z: Float = 0) -> HRect {
        let rect = HRect(size: 10)
        rect.position = [x, y, z]
        return rect
    }

    private func settle(_ attractor: HAttractor, frames: Int = 5000) {
        for _ in 0..<frames { attractor.run() }
    }

    private func isNear(_ a: HVector, _ b: HVector, within tolerance: Float = 0.05) -> Bool {
        (a - b).magnitude < tolerance
    }

    @Test func attractsToTheForce() {
        let target = rect(130, 100)
        let attractor = HAttractor(forces: [HAttractionForce(x: 100, y: 100, radius: 50)])
        attractor.addTarget(target)
        settle(attractor)
        #expect(isNear(target.position, [100, 100, 0]))
    }

    @Test func repelsToTheEdgeOfTheForce() {
        let target = rect(130, 100, 40)
        let attractor = HAttractor(forces: [HAttractionForce(x: 100, y: 100, z: 40, radius: 50, mode: .repel)])
        attractor.addTarget(target)
        settle(attractor)
        #expect(isNear(target.position, [150, 100, 40]))
    }

    @Test func leavesTargetsOutOfReachAlone() {
        let target = rect(151, 100)
        let attractor = HAttractor(forces: [HAttractionForce(x: 100, y: 100, radius: 50)])
        attractor.addTarget(target)
        settle(attractor, frames: 10)
        #expect(target.position == [151, 100, 0])
    }

    @Test func addsUpOverlappingForces() {
        let target = rect(100, 100)
        let attractor = HAttractor(forces: [
            HAttractionForce(x: 110, y: 100, radius: 50),
            HAttractionForce(x: 100, y: 120, radius: 50)
        ])
        attractor.addTarget(target)
        settle(attractor)
        #expect(isNear(target.position, [110, 120, 0]))
    }

    @Test func glidesHomeWhenTheForceMovesAway() {
        let target = rect(130, 100)
        let attractor = HAttractor(forces: [HAttractionForce(x: 100, y: 100, radius: 50)])
        attractor.addTarget(target)
        settle(attractor)
        attractor.forces[0].position = [900, 900, 0]
        settle(attractor)
        #expect(isNear(target.position, [130, 100, 0]))
    }

    /// Worked out by hand from HAttractor.java.
    @Test func firstFramesMatchTheOriginalFormula() {
        let target = rect(0, 0)
        let attractor = HAttractor(forces: [HAttractionForce(x: 100, y: 0, radius: 200)])
        attractor.addTarget(target, maxSpeed: 4, maxForce: 0.5)
        var positions: [Float] = []
        for _ in 0..<3 { attractor.run(); positions.append(target.position.x) }
        #expect(positions == [0.5, 1.5, 3])
    }

    @Test func neverExceedsMaxSpeed() {
        let target = rect(0, 0)
        let attractor = HAttractor(forces: [HAttractionForce(x: 300, y: 200, radius: 500)])
        attractor.addTarget(target, maxSpeed: 3, maxForce: 1)
        for _ in 0..<300 {
            let before = target.position
            attractor.run()
            #expect((target.position - before).magnitude <= 3.001)
        }
    }

    @Test func debugPaintsMovingTargetsRedAndRestoresThem() {
        let target = rect(130, 100)
        target.fill = .green
        let attractor = HAttractor(forces: [HAttractionForce(x: 100, y: 100, radius: 50)])
        attractor.isDebugEnabled = true
        attractor.addTarget(target)
        attractor.run()
        #expect(target.fill == .red)
        settle(attractor)
        #expect(target.fill == .green)
    }

    @Test func removedTargetsStayPut() {
        let target = rect(130, 100)
        let attractor = HAttractor(forces: [HAttractionForce(x: 100, y: 100, radius: 50)])
        attractor.addTarget(target)
        settle(attractor, frames: 5)
        attractor.removeTarget(target)
        let position = target.position
        settle(attractor, frames: 5)
        #expect(attractor.targetCount == 0)
        #expect(target.position == position)
    }

    @Test func resetOriginMovesHome() {
        let target = rect(130, 100)
        let attractor = HAttractor(forces: [HAttractionForce(x: 100, y: 100, radius: 50)])
        attractor.addTarget(target)
        target.position = [400, 400, 0]
        attractor.resetOrigin(of: target)
        settle(attractor, frames: 20)
        #expect(target.position == [400, 400, 0])
    }
}
