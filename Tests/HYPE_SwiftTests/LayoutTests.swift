import Foundation
import Testing
@testable import HYPE_Swift

private func distance(_ a: HVector, _ b: HVector) -> Float {
    let d = a - b
    return (d * d).sum().squareRoot()
}

@MainActor
struct LayoutTests {
    @Test func circleGoesAroundClockwise() {
        let layout = HCircleLayout(center: [100, 100, 0], radius: 50, angleStep: 90)
        for (i, point) in [[150, 100, 0], [100, 150, 0], [50, 100, 0], [100, 50, 0]].enumerated() as EnumeratedSequence<[HVector]> {
            #expect(distance(layout.point(at: i), point) < 0.01)
        }
    }

    @Test func hexagonsHaveTheirNeighborsAtTheSameDistance() {
        let layout = HHexLayout(center: [10, 10, 0], spacing: 40)
        #expect(layout.point(at: 0) == [10, 10, 0])
        #expect((1...6).allSatisfy { layout.ring(at: $0) == 1 })
        #expect(layout.ring(at: 7) == 2)
        let distances = (1...6).map { distance(layout.point(at: $0), layout.point(at: 0)) }
        #expect(distances.max()! - distances.min()! < 0.1)
        // No two in the same place.
        let points = (0..<100).map { layout.point(at: $0) }
        for i in points.indices { #expect(!points[..<i].contains { distance($0, points[i]) < 1 }) }
    }

    @Test func packedCirclesDoNotOverlap() {
        let layout = HPackingLayout(width: 300, height: 300, count: 60, maximumSize: 60)
        #expect(layout.circles.count > 10)
        for (i, a) in layout.circles.enumerated() {
            for b in layout.circles[..<i] {
                #expect(distance(a.center, b.center) >= (a.diameter + b.diameter) / 2 - 0.01)
            }
        }
    }

    @Test func shapeLayoutStaysInsideTheShape() {
        let star = HPath.star(points: 5, depth: 0.5)
        star.resize(to: 200)
        star.position = [300, 300, 0]
        var layout = HShapeLayout(star)
        for _ in 0..<50 {
            let point = layout.next()
            #expect(point.map { star.contains($0) } == true)
        }
        var empty = HShapeLayout(HRect(size: 0))
        #expect(empty.next() == nil)
    }

    @Test func spherePointsAreOnTheSphere() {
        let arrangements: [HSphereLayout.Arrangement] = [.grid(columns: 8, rows: 6), .spiral(points: 50, turns: 4)]
        for arrangement in arrangements {
            let layout = HSphereLayout(center: [5, 6, 7], radius: 90, arrangement: arrangement)
            for i in 0..<40 { #expect(abs(distance(layout.point(at: i), [5, 6, 7]) - 90) < 0.01) }
        }
    }

    @Test func polarSpiralsOutward() {
        let layout = HPolarLayout(center: [0, 0, 0], length: 2, angleStep: 20)
        let distances = (0..<20).map { distance(layout.point(at: $0), .zero) }
        #expect(distances == distances.sorted())
        #expect(distances.last! > distances.first!)
    }
}

@MainActor
struct DrawableTests {
    @Test func hitTestingFollowsPositionAnchorAndRotation() {
        let rect = HRect(width: 100, height: 20)
        rect.anchor = .center
        rect.position = [200, 200, 0]
        #expect(rect.contains([240, 200, 0]))
        #expect(!rect.contains([200, 240, 0]))
        rect.rotation.z = 90
        #expect(!rect.contains([240, 200, 0]))
        #expect(rect.contains([200, 240, 0]))
    }

    @Test func pathsAndEllipsesAreHitOnlyInside() {
        let ellipse = HEllipse(radius: 50)
        #expect(ellipse.contains([50, 50, 0]))
        #expect(!ellipse.contains([3, 3, 0]))
        let triangle = HPath(.closed, vertices: [.init([0, 0]), .init([1, 0]), .init([0, 1])])
        triangle.resize(to: 100)
        #expect(triangle.contains([20, 20, 0]))
        #expect(!triangle.contains([80, 80, 0]))
    }

    @Test func boundsHoldARotatedShape() {
        let rect = HRect(size: 100)
        rect.anchor = .center
        rect.rotation.z = 45
        #expect(abs(rect.bounds.width - 141.42) < 0.1)
        #expect(abs(rect.bounds.midX) < 0.1)
    }

    @Test func childrenGrowWithTheirParent() {
        let parent = HRect(size: 100)
        parent.transformsChildren = true
        let child = parent.add(HRect(size: 20))
        child.position = [50, 50, 0]
        parent.resize(width: 200, height: 100)
        #expect(child.width == 40 && child.height == 20)
        #expect(child.position == [100, 50, 0])
        child.removeFromParent()
        #expect(parent.children.isEmpty && child.parent == nil)
    }

    @Test func childrenTakeTheStyle() {
        let parent = HGroup()
        parent.stylesChildren = true
        let child = parent.add(HRect())
        parent.fill = .red
        #expect(child.fill == .red)
    }

    @Test func copiesStandAlone() {
        let original = HRect(size: 30, cornerRadius: 4)
        original.fill = .blue
        original.position = [1, 2, 3]
        let copy = original.copy()
        copy.position = .zero
        copy.fill = .red
        #expect(original.position == [1, 2, 3] && original.fill == .blue)
        #expect(copy.width == 30 && copy.cornerRadii.topLeft == 4)
    }

    @Test func proportionalShapesKeepTheirRatio() {
        let rect = HRect(width: 100, height: 50)
        rect.isProportional = true
        rect.width = 200
        #expect(rect.height == 100)
    }

    @Test func readsSVG() throws {
        let source = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 10">
        <g fill="#ff0000"><rect x="0" y="0" width="10" height="10"/><circle cx="15" cy="5" r="5"/></g>
        <path d="M0 0 L20 0 L20 10 Z" style="fill:none;stroke:#00f;stroke-width:2"/>
        </svg>
        """
        let file = FileManager.default.temporaryDirectory.appending(path: "\(UUID()).svg")
        try source.write(to: file, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: file) }
        let svg = try #require(HSVG(contentsOf: file))
        #expect(svg.width == 20 && svg.height == 10)
        #expect(svg.children.map(\.count) == [2, 1])
        #expect(svg.children[0][0].fill == .red)
        #expect(svg.children[1][0].fill == nil)
        #expect(svg.children[1][0].stroke == HStroke(.blue, width: 2))
    }
}
