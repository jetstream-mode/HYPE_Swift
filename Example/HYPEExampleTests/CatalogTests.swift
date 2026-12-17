import CoreGraphics
import Testing
@testable import HYPEExample
@testable import HYPE_Swift

@MainActor
struct CatalogTests {
    @Test func namesAreUnique() {
        let names = Catalog.sections.flatMap { $0.examples.map(\.name) }
        #expect(names.count == 285)
        #expect(Set(names).count == names.count)
    }

    /// Runs every sketch for a moment, with a finger going down, moving around and lifting.
    @Test(arguments: await MainActor.run { Catalog.sections.map(\.name) })
    func sketchesSurviveTouches(section name: String) throws {
        let section = try #require(Catalog.sections.first { $0.name == name })
        let size = CGSize(width: 300, height: 500)
        for example in section.examples {
            let sketch = example.makeSketch()
            #expect(HRenderer.snapshot(of: sketch, size: size, frames: 2) != nil, "\(example.name)")
            for touch in 0..<2 {
                sketch.hasBeenTouched = true
                sketch.isTouching = true
                for step in 0..<10 {
                    sketch.touchLocation = [Float(step * 90), Float(900 - step * 70 - touch * 100), 0]
                    if step == 0 { sketch.touchBegan() }
                    sketch.advance(viewSize: size)
                }
                sketch.isTouching = false
                sketch.touchEnded()
            }
            #expect(HRenderer.snapshot(of: sketch, size: size, frames: 2) != nil, "\(example.name)")
        }
    }
}
