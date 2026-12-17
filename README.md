# HYPE Swift

A Swift port of [HYPE_processing](https://github.com/hype/hype_processing), the creative coding framework by Joshua Davis, James Cruz, Benjamin Fox and Christopher Tino. See what HYPE can do at [hypeframework.io](https://www.hypeframework.io).

HYPE does the heavy lifting of motion and layout, so you can make a lot happen with little code. This package brings it to iOS and iPadOS, drawn with Metal, for use in UIKit and SwiftUI.

The goal is a complete port. It starts with **HAttractor**; see [what is ported so far](#status).

## Requirements

- iOS or iPadOS 17
- Xcode 16

## Installation

In Xcode, choose **File › Add Package Dependencies…** and enter:

```
https://github.com/jetstream-mode/HYPE_Swift.git
```

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/jetstream-mode/HYPE_Swift.git", branch: "main")
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "HYPE_Swift", package: "HYPE_Swift")
    ])
]
```

## Make a sketch

A sketch is a subclass of `HSketch`. As in Processing, `setup()` runs once and `draw(in:)` runs 60 times a second.

In this one, an `HAttractor` pulls a grid of squares toward the center of the stage:

```swift
import CoreGraphics
import HYPE_Swift

final class AttractorSketch: HSketch {
    private let attractor = HAttractor(forces: [
        HAttractionForce(x: 450, y: 450, radius: 250)
    ])
    private var rects: [HRect] = []

    // Scaled to fit the view. Leave this out for a stage the size of the view.
    override var stageSize: CGSize? { CGSize(width: 900, height: 900) }

    override func setup() {
        let grid = HGridLayout(columns: 24, start: [36, 36, 0], spacing: [36, 36, 0])
        for point in grid.prefix(576) {
            let rect = HRect(size: 35, cornerRadius: 6)
            rect.fill = HColor(hex: 0xECECEC)
            rect.stroke = nil
            rect.anchor = .center
            rect.position = point  // set this before addTarget: it is the rect's home
            rects.append(rect)
            attractor.addTarget(rect, maxSpeed: 14, maxForce: 0.14)
        }
    }

    override func draw(in g: HGraphics) {
        g.background(HColor(hex: 0x242424))
        attractor.run()
        rects.forEach { $0.draw(in: g) }
    }
}
```

### Show it in SwiftUI

Keep the sketch in `@State` and hand it to `HYPEView`:

```swift
import HYPE_Swift
import SwiftUI

struct AttractorView: View {
    @State private var sketch = AttractorSketch()

    var body: some View {
        HYPEView(sketch)
            .ignoresSafeArea()
    }
}
```

### Show it in UIKit

Add a `HYPEUIView` like any other view:

```swift
import HYPE_Swift
import UIKit

final class AttractorViewController: UIViewController {
    private let hypeView = HYPEUIView(sketch: AttractorSketch())

    override func viewDidLoad() {
        super.viewDidLoad()
        hypeView.frame = view.bounds
        hypeView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(hypeView)
    }
}
```

Set `hypeView.isPaused` to freeze the sketch, or `hypeView.sketch` to show another one.

## More with HAttractor

**Push instead of pull**, or mix the two:

```swift
let attractor = HAttractor(forces: [
    HAttractionForce(x: 250, y: 450, radius: 210, mode: .repel),
    HAttractionForce(x: 650, y: 450, radius: 210, mode: .attract)
])
```

**Follow a finger** by moving a force before each run:

```swift
override func draw(in g: HGraphics) {
    g.background(.black)
    attractor.forces[0].position = touchLocation
    attractor.run()
    rects.forEach { $0.draw(in: g) }
}
```

**Go 3D** with a `z` for the force, `HBox` targets, and `g.lights()` before drawing them.

**See what moves** with `attractor.isDebugEnabled = true`, which paints moving targets red.

Good to know:

- A force reaches a target when the target's *home* is within its radius, wherever the target is now. Without a force it glides back home. `resetOrigin(of:)` makes its current spot its home.
- `maxSpeed` is the distance per frame. `maxForce` is how quickly a target can change course: low values glide and overshoot.

## Example app

Open `Example/HYPEExample.xcodeproj` and run it. It has all eight HAttractor examples from the original, each shown with either SwiftUI or UIKit. To run on a device, choose your team under **Signing & Capabilities**.

## Coming from Processing

Class names are the same. Chained setters became Swift properties and initializers:

| HYPE_processing | HYPE Swift |
| --- | --- |
| `size(900, 900)` | `override var stageSize` |
| `draw()` | `draw(in g: HGraphics)` |
| `new HRect(35).rounding(6)` | `HRect(size: 35, cornerRadius: 6)` |
| `.fill(#ECECEC)` | `.fill = HColor(hex: 0xECECEC)` |
| `.noStroke()`, `.noFill()` | `.stroke = nil`, `.fill = nil` |
| `.anchorAt(H.CENTER)` | `.anchor = .center` |
| `.loc(x, y)` | `.position = [x, y, 0]` |
| `new HGridLayout().cols(24).spacing(36, 36)` | `HGridLayout(columns: 24, spacing: [36, 36, 0])` |
| `layout.getNextPoint()` | `for point in layout.prefix(576)` |
| `new HAttractor(x, y, r)` | `HAttractor(forces: [HAttractionForce(x: x, y: y, radius: r)])` |
| `.repelMode()` | `HAttractionForce(…, mode: .repel)` |
| `attractor.getForce(0).loc(x, y)` | `attractor.forces[0].position = [x, y, 0]` |
| `.debugMode(true)` | `.isDebugEnabled = true` |
| `mouseX`, `mouseY` | `touchLocation.x`, `touchLocation.y` |
| `rotateY(radians(r))` | `g.rotateY(degrees: r)` |

A few things work differently:

- There is no `H.init(this)` or `H.drawStage()`. Call `run()` on your behaviors and `draw(in:)` on your drawables, as HYPE 2.1 recommends.
- Every frame starts out empty, also without a call to `background`.
- An `HBox` is anchored at its center, and `.center` means just that.

## Status

| | Ported |
| --- | --- |
| Behaviors | `HAttractor` |
| Layouts | `HGridLayout` |
| Drawables | `HRect`, `HBox` (without textures) |

Still to come for all drawables: children, hit testing and copying. After that, the rest of HYPE.

## Credits

HYPE_processing is maintained by [Joshua Davis](https://github.com/hype/), with contributions from James Cruz, [Benjamin Fox](https://github.com/tracerstar) and [Christopher Tino](https://github.com/christophertino).

## License

HYPE Swift is available under the BSD 3-Clause license, the same as HYPE_processing. See [LICENSE](LICENSE), which includes the original copyright notice.
