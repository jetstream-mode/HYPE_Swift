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
        override func draw() { body(g) }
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
        #expect(try center(rotation: 30, lit: true) == 239)  // 128 + 128 * cos 30°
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
        for _ in 0..<3 { sketch.advance(viewSize: CGSize(width: 40, height: 30)) }
        #expect(sketch.setups == 1)
        #expect(sketch.frameCount == 3)
        #expect(sketch.width == 40)
    }

    private func shape<Shape: HDrawable>(_ shape: Shape, fill: HColor = .red) -> Shape {
        shape.fill = fill
        shape.stroke = nil
        shape.anchor = .center
        shape.position = [50, 50, 0]
        return shape
    }

    @Test func everyShapeDrawsItsCenter() throws {
        let shapes: [HDrawable] = [
            HEllipse(radius: 20), HPath.polygon(sides: 5), HSprite(size: 40), HSphere(radius: 20),
            HIcosahedron(size: 40), HCylinder(), HImage(HBitmap(width: 4, height: 4) { _, _ in .white })
        ]
        for drawable in shapes {
            let item = shape(drawable)
            item.resize(to: 40)
            let pixel = try render { item.draw(in: $0) }
            #expect(pixel(50, 50) == 0xFF0000, "\(type(of: drawable))")
            #expect(pixel(5, 5) == 0, "\(type(of: drawable))")
        }
    }

    @Test func pathsKeepTheirHollows() throws {
        // A U: the middle of its open side stays empty.
        let path = HPath(.closed, vertices: [[0, 0], [0.3, 0], [0.3, 0.7], [0.7, 0.7], [0.7, 0], [1, 0], [1, 1], [0, 1]].map {
            HPath.Vertex($0)
        })
        let item = shape(path)
        item.resize(to: 80)
        let pixel = try render { item.draw(in: $0) }
        #expect(pixel(15, 50) == 0xFF0000)
        #expect(pixel(50, 80) == 0xFF0000)
        #expect(pixel(50, 30) == 0)
    }

    @Test func outlinesCoverTheirWholeWidthOfTheFill() throws {
        let path = HPath.polygon(sides: 4, angle: 45)
        path.vertices = [.init([0, 0]), .init([1, 0]), .init([1, 1]), .init([0, 1])]
        let item = shape(path, fill: .blue)
        item.stroke = HStroke(.red, width: 8)
        item.resize(to: 60)
        let pixel = try render { item.draw(in: $0) }
        #expect(pixel(50, 17) == 0xFF0000)
        #expect(pixel(50, 22) == 0xFF0000)
        #expect(pixel(50, 26) == 0x0000FF)
    }

    @Test func textIsDrawn() throws {
        let pixel = try render { $0.text("I", x: 50, y: 90, size: 100, isCentered: true, fill: .white) }
        #expect(pixel(50, 50) == 0xFFFFFF)
        #expect(pixel(10, 50) == 0)
    }

    @Test func drawingOrderIgnoresDepth() throws {
        for (mode, expected) in [(HGraphics.DepthMode.nearest, 0xFF0000), (.drawingOrder, 0x0000FF), (.sorted, 0xFF0000)] {
            let pixel = try render { g in
                g.depthMode = mode
                g.push()
                g.translate([0, 0, 10])
                g.rect(x: 20, y: 20, width: 60, height: 60, fill: .red, stroke: nil)
                g.pop()
                g.rect(x: 0, y: 0, width: 100, height: 100, fill: .blue, stroke: nil)
            }
            #expect(pixel(50, 50) == expected, "\(mode)")
        }
    }

    private final class CanvasSketch: HSketch {
        let canvas = HCanvas(width: 100, height: 100)
        let rect = HRect(size: 20)

        override func setup() {
            rect.fill = .white
            rect.stroke = nil
            canvas.add(rect)
        }

        override func draw() {
            rect.position.x = Float(frameCount - 1) * 30
            canvas.draw(in: g)
        }
    }

    @Test(arguments: [(true, Float(0)), (false, 0), (false, 0.2)]) func canvasRemembers(clears: Bool, fade: Float) throws {
        let sketch = CanvasSketch()
        sketch.canvas.clearsEachFrame = clears
        sketch.canvas.fade = fade
        let image = try #require(HRenderer.snapshot(of: sketch, size: CGSize(width: 100, height: 100), frames: 3))
        let bytes = try #require(image.dataProvider?.data) as Data
        func brightness(_ x: Int) -> Int { Int(bytes[10 * image.bytesPerRow + x * 4]) }
        #expect(brightness(70) > 250)
        if clears {
            #expect(brightness(10) == 0)
        } else if fade == 0 {
            #expect(brightness(10) > 250)
        } else {
            #expect(brightness(10) > 0 && brightness(10) < brightness(40) && brightness(40) < 250)
        }
    }

    @Test func offscreenMatchesTheSnapshot() throws {
        let size = CGSize(width: 100, height: 100)
        let snapshot = try #require(HRenderer.snapshot(of: CanvasSketch(), size: size, frames: 3))

        let offscreen = HOffscreen(sketch: CanvasSketch(), pixelSize: size)
        let target = try #require(HRenderer.makeTexture(
            HOffscreen.pixelFormat, width: 100, height: 100, samples: 1, usage: [.renderTarget, .shaderRead]
        ))
        for _ in 0..<3 {
            let commands = try #require(HOffscreen.commandQueue.makeCommandBuffer())
            #expect(offscreen.step(using: commands) { target })
            commands.commit()
            commands.waitUntilCompleted()
        }
        let image = try #require(HRenderer.image(from: target))
        let expected = try #require(snapshot.dataProvider?.data) as Data
        let actual = try #require(image.dataProvider?.data) as Data
        #expect(actual == expected)
    }

    @Test func offscreenSkipsWhileTheGPUIsBusy() throws {
        let offscreen = HOffscreen(sketch: CanvasSketch(), pixelSize: CGSize(width: 10, height: 10))
        let target = try #require(HRenderer.makeTexture(
            HOffscreen.pixelFormat, width: 10, height: 10, samples: 1, usage: [.renderTarget, .shaderRead]
        ))
        // Encoded but never committed, so these frames stay in flight.
        let held = try #require(HOffscreen.commandQueue.makeCommandBuffer())
        for _ in 0..<3 { #expect(offscreen.step(using: held) { target }) }
        var asked = false
        let next = try #require(HOffscreen.commandQueue.makeCommandBuffer())
        #expect(!offscreen.step(using: next) { asked = true; return target })
        #expect(!asked)
        #expect(offscreen.sketch.frameCount == 3)
        held.commit()
        held.waitUntilCompleted()
        // Completion handlers free the frames, and may run just after the wait returns.
        var stepped = false
        for _ in 0..<50 where !stepped {
            stepped = offscreen.step(using: next) { target }
            if !stepped { Thread.sleep(forTimeInterval: 0.01) }
        }
        #expect(stepped)
        next.commit()
    }

    @Test func screenshotsAreSaved() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let screenshot = HScreenshot(frames: 2...6, every: 2, folder: folder)
        let sketch = ClosureSketch { $0.background(.red) }
        let size = CGSize(width: 40, height: 40)
        let renderer = HRenderer()
        for _ in 0..<8 {
            sketch.advance(viewSize: size)
            screenshot.run(in: sketch)
            let image = try #require(renderer.image(of: sketch.g, size: size))
            sketch.g.captureHandlers.forEach { $0(image) }
        }
        for _ in 0..<50 where ((try? FileManager.default.contentsOfDirectory(atPath: folder.path).count) ?? 0) < 3 {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).count == 3)
    }
}
