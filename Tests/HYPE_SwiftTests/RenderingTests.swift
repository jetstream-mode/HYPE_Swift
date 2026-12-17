import Foundation
import Testing
@testable import HYPE_Swift

@MainActor
struct RenderingTests {
    private final class ClosureSketch: HSketch {
        let stage: CGSize?
        let body: (HGraphics) -> Void
        var setups = 0

        init(stage: CGSize? = nil, _ body: @escaping (HGraphics) -> Void) {
            self.stage = stage
            self.body = body
        }

        override var stageSize: CGSize? { stage }
        override func setup() { setups += 1 }
        override func draw(in g: HGraphics) { body(g) }
    }

    /// Renders one frame and returns a function that reads a pixel as 0xRRGGBB.
    private func render(
        stage: CGSize? = nil, size: CGSize = CGSize(width: 100, height: 100), _ body: @escaping (HGraphics) -> Void
    ) throws -> (Int, Int) -> Int {
        let sketch = ClosureSketch(stage: stage, body)
        let image = try #require(HRenderer.snapshot(of: sketch, size: size, frames: 1))
        let bytes = try #require(image.dataProvider?.data) as Data
        return { x, y in
            let i = y * image.bytesPerRow + x * 4
            return Int(bytes[i + 2]) << 16 | Int(bytes[i + 1]) << 8 | Int(bytes[i])
        }
    }

    @Test func backgroundCoversEarlierDrawing() throws {
        let pixel = try render { g in
            g.rect(x: 0, y: 0, width: 100, height: 100, fill: .red, stroke: nil)
            g.background(HColor(hex: 0x242424))
        }
        #expect(pixel(50, 50) == 0x242424)
    }

    @Test func rectsSitWhereTheyShould() throws {
        let pixel = try render { g in
            g.background(.black)
            let rect = HRect(width: 20, height: 10)
            rect.position = [30, 60, 0]
            rect.fill = .green
            rect.stroke = nil
            rect.draw(in: g)
            rect.position = [80, 20, 0]
            rect.anchor = .center
            rect.rotation.z = 90
            rect.fill = .blue
            rect.draw(in: g)
        }
        #expect(pixel(30, 60) == 0x00FF00)
        #expect(pixel(49, 69) == 0x00FF00)
        #expect(pixel(29, 60) == 0)
        #expect(pixel(50, 69) == 0)
        #expect(pixel(75, 10) == 0x0000FF)
        #expect(pixel(84, 29) == 0x0000FF)
        #expect(pixel(70, 20) == 0)
    }

    @Test func roundedCornersAreCutOff() throws {
        let pixel = try render { g in
            g.background(.black)
            g.rect(x: 10, y: 10, width: 80, height: 80,
                   cornerRadii: .init(topLeft: 30), fill: .white, stroke: nil)
        }
        #expect(pixel(12, 12) == 0)
        #expect(pixel(88, 11) == 0xFFFFFF)
        #expect(pixel(88, 88) == 0xFFFFFF)
        #expect(pixel(11, 88) == 0xFFFFFF)
    }

    @Test func strokesAreCenteredOnTheEdge() throws {
        let pixel = try render { g in
            g.background(.black)
            g.rect(x: 20, y: 20, width: 60, height: 60, fill: .green, stroke: HStroke(.red, width: 4))
        }
        #expect(pixel(18, 18) == 0xFF0000)
        #expect(pixel(21, 50) == 0xFF0000)
        #expect(pixel(22, 50) == 0x00FF00)
        #expect(pixel(17, 50) == 0)
    }

    @Test func laterWinsAtEqualDepthAndNearerWinsOtherwise() throws {
        let pixel = try render { g in
            g.background(.black)
            g.push()
            g.translate(z: 5)
            g.rect(x: 0, y: 0, width: 30, height: 100, fill: .red, stroke: nil)
            g.pop()
            g.rect(x: 0, y: 0, width: 100, height: 100, fill: .green, stroke: nil)
            g.rect(x: 60, y: 0, width: 40, height: 100, fill: .blue, stroke: nil)
        }
        #expect(pixel(10, 50) == 0xFF0000)
        #expect(pixel(45, 50) == 0x00FF00)
        #expect(pixel(80, 50) == 0x0000FF)
    }

    @Test func lightsFollowTheFaceDirection() throws {
        func center(rotation: Float, lit: Bool) throws -> Int {
            try render { g in
                g.background(.black)
                if lit { g.lights() }
                let box = HBox(size: 40)
                box.position = [50, 50, 0]
                box.rotation.y = rotation
                box.fill = .white
                box.stroke = nil
                box.draw(in: g)
            }(50, 50) & 0xFF
        }
        #expect(try center(rotation: 0, lit: true) == 255)
        #expect(try center(rotation: 30, lit: true) == 238)  // 0.5 + 0.5 * cos 30°
        #expect(try center(rotation: 30, lit: false) == 255)
    }

    @Test func linesBehindTheCameraAreCutOff() throws {
        let pixel = try render { g in
            g.background(.black)
            g.line(from: [50, 50, -100], to: [50, 2000, 1000], stroke: HStroke(.red, width: 4))
            g.line(from: [0, 10, 0], to: [100, 10, 0], stroke: HStroke(.green, width: 2))
        }
        #expect(pixel(50, 95) == 0xFF0000)
        #expect(pixel(50, 20) == 0)
        #expect(pixel(50, 10) == 0x00FF00)
    }

    @Test func stageIsCenteredAndScaledToFit() throws {
        let pixel = try render(stage: CGSize(width: 10, height: 10), size: CGSize(width: 100, height: 200)) { g in
            g.background(.black)
            g.rect(x: 0, y: 0, width: 5, height: 5, fill: .red, stroke: nil)
            g.rect(x: 5, y: 10, width: 5, height: 3, fill: .blue, stroke: nil)  // below the stage
        }
        #expect(pixel(1, 51) == 0xFF0000)
        #expect(pixel(48, 98) == 0xFF0000)
        #expect(pixel(25, 48) == 0)
        #expect(pixel(75, 160) == 0x0000FF)
    }

    @Test func touchesMapToTheStage() {
        let fit = StageFit(stage: CGSize(width: 900, height: 900), view: CGSize(width: 300, height: 500))
        #expect(fit.stagePoint(fromView: CGPoint(x: 150, y: 250)) == [450, 450, 0])
        #expect(fit.stagePoint(fromView: CGPoint(x: 0, y: 100)) == [0, 0, 0])
    }

    @Test func setupRunsOnceBeforeTheFirstFrame() {
        let sketch = ClosureSketch { _ in }
        let graphics = HGraphics()
        for _ in 0..<3 { sketch.advance(in: graphics, viewSize: CGSize(width: 40, height: 30)) }
        #expect(sketch.setups == 1)
        #expect(sketch.frameCount == 3)
        #expect(sketch.width == 40)
    }
}
