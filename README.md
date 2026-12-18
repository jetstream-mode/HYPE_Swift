# HYPE Swift

A Swift port of [HYPE_processing](https://github.com/hype/hype_processing), the creative coding framework by Joshua Davis, James Cruz, Benjamin Fox and Christopher Tino. See what HYPE can do at [hypeframework.io](https://www.hypeframework.io).

HYPE does the heavy lifting of motion and layout, so you can make a lot happen with little code. This package brings it to iOS and iPadOS, drawn with Metal, for use in UIKit and SwiftUI.

This is a port of HYPE 2.1.0, with all its classes that the examples use, and all 285 examples. See [what is in it](#whats-in-it).

## Requirements

- iOS or iPadOS 17
- Xcode 16

## Installation

In Xcode, choose **File › Add Package Dependencies…**, enter the address below, and keep the rule **Up to Next Major Version** from 2.1.0:

```
https://github.com/jetstream-mode/HYPE_Swift.git
```

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/jetstream-mode/HYPE_Swift.git", from: "2.1.0")
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "HYPE_Swift", package: "HYPE_Swift")
    ])
]
```

## Make a sketch

A sketch is a subclass of `HSketch`. As in Processing, `setup()` runs once and `draw()` runs 60 times a second. Draw on `g`, the surface of the sketch.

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

    override func draw() {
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

### Draw it offscreen

To put a sketch somewhere other than a view, such as a texture on a RealityKit surface, step it with `HOffscreen`. Each step runs one frame and encodes its drawing into your command buffer, resolved into your texture:

```swift
import HYPE_Swift
import Metal

await HOffscreen.prepare()  // optional: builds the shaders off the main thread
let size = CGSize(width: 1024, height: 1024)
let offscreen = HOffscreen(sketch: AttractorSketch(), pixelSize: size)

// once a frame, into a texture of HOffscreen.pixelFormat and that size, usable as a render target:
let commands = HOffscreen.commandQueue.makeCommandBuffer()!
offscreen.step(using: commands) { texture }
commands.commit()
```

Make the texture on `HOffscreen.device`. Its colors come out premultiplied by their alpha. A step never waits for the GPU: while three earlier frames are still being drawn, it skips the frame, returns `false`, and doesn't ask for the texture.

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
override func draw() {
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

Open `Example/HYPEExample.xcodeproj` and run it. It has all the examples of the original, grouped by class. Each runs in both SwiftUI and UIKit. Where the originals use the mouse or keyboard, use your finger. To run on a device, choose your team under **Signing & Capabilities**.

The largest examples, such as `HNoiseLoop_016`, need a release build to reach 60 frames a second: choose **Product › Scheme › Edit Scheme… › Run › Release**.

The code of an example is in `Example/HYPEExample/Sketches`, in the folder of its class.

## Coming from Processing

Class names are the same. Chained setters became Swift properties and initializers:

| HYPE_processing | HYPE Swift |
| --- | --- |
| `size(900, 900)` | `override var stageSize` |
| `void draw()` | `override func draw()` |
| `this.g` | `g` |
| `new HRect(35).rounding(6)` | `HRect(size: 35, cornerRadius: 6)` |
| `.fill(#ECECEC)` | `.fill = HColor(hex: 0xECECEC)` |
| `.noStroke()`, `.noFill()` | `.stroke = nil`, `.fill = nil` |
| `.anchorAt(H.CENTER)` | `.anchor = .center` |
| `.loc(x, y)` | `.position = [x, y, 0]` |
| `new HGridLayout().cols(24).spacing(36, 36)` | `HGridLayout(columns: 24, spacing: [36, 36, 0])` |
| `layout.getNextPoint()` | `layout.point(at: i)`, `layout.next()` or `for point in layout.prefix(576)` |
| `new HAttractor(x, y, r)` | `HAttractor(forces: [HAttractionForce(x: x, y: y, radius: r)])` |
| `.repelMode()` | `HAttractionForce(…, mode: .repel)` |
| `attractor.getForce(0).loc(x, y)` | `attractor.forces[0].position = [x, y, 0]` |
| `.debugMode(true)` | `.isDebugEnabled = true` |
| `mouseX`, `mouseY` | `touchLocation.x`, `touchLocation.y` |
| `mousePressed()` | `override func touchBegan()` |
| `rotateY(radians(r))` | `g.rotateY(degrees: r)` |
| `.size(50)`, `.scale(2)` | `.resize(to: 50)`, `.scale(by: 2)` |
| `.fill(#FF3300, 128)` | `.fill = HColor(hex: 0xFF3300, alpha: 0.5)` |
| `.visibility(false)` | `.isHidden = true` |
| `.createCopy()` | `.copy()` |
| `new HOscillator().range(0, 9).speed(1).freq(2).currentStep(i)` | `HOscillator(from: 0, to: 9, speed: 1, frequency: 2, step: i)` |
| `oscillator.cur()` | `oscillator.value` |
| `new HTween().start(a).end(b).ease(0.1)` | `HTween(from: a, to: b, ease: 0.1)` |
| `.loopLength(1).frameRate(n)` | `loopLength: n / 60` |
| `new HColorPool(#FFFFFF, #FF3300)` | `HColorPool(hex: 0xFFFFFF, 0xFF3300)` |
| `colors.getColor()`, `colors.getColor(i)` | `colors.randomColor()`, `colors.color(seed: i)` |
| `colors.fillOnly()` | `HColorPool(hex: …, parts: .fill)` |
| `new HCanvas(P3D).autoClear(false).fade(5)` | `canvas.clearsEachFrame = false`, `canvas.fade = 5 / 255` |
| `new HTimer().interval(2000)` | `HTimer(seconds: 2)` |
| `timer.fired()` | `timer.hasFired` |
| `loadImage("a.png")`, `new HShape("a.svg")` | `HBitmap(named: "a.png")`, `HShape(HSVG(named: "a")!)` |
| `hint(DISABLE_DEPTH_TEST)` | `g.depthMode = .drawingOrder` |
| `hint(ENABLE_DEPTH_SORT)` | `g.depthMode = .sorted` |

A few things work differently:

- There is no `H.init(this)` or `H.drawStage()`. Call `run()` on your behaviors and `draw(in: g)` on your drawables, as HYPE 2.1 recommends.
- Every frame starts out empty, also without a call to `background`. To keep what you drew, put it on an `HCanvas` with `clearsEachFrame` off.
- Colors, alpha and `fade` go from 0 to 1, and angles are in degrees.
- Solid shapes such as `HBox` are anchored at their center, and `.center` means just that. An `HSphere` is as large as its radius says.
- `HTimer` counts frames, so it keeps in step with the rest of the sketch.
- `HScreenshot` saves to `Documents/output` in your app.

## What's in it

| | |
| --- | --- |
| Behaviors | `HAttractor`, `HColorLightness`, `HFollow`, `HMagneticField`, `HNoiseLoop`, `HOrbiter`, `HOrbiter3D`, `HOscillator`, `HParticles`, `HProximity`, `HRandomTrigger`, `HRotate`, `HSwarm`, `HTimer`, `HTween`, `HVelocity` |
| Layouts | `HCircleLayout`, `HGridLayout`, `HHexLayout`, `HPackingLayout`, `HPolarLayout`, `HShapeLayout`, `HSphereLayout` |
| Colors | `HColorField`, `HColorPool`, `HColorTransform`, `HGroupColorPool`, `HPixelColorist` |
| Drawables | `HBox`, `HCanvas`, `HCylinder`, `HEllipse`, `HGroup`, `HIcosahedron`, `HImage`, `HPath`, `HRect`, `HShape`, `HSphere`, `HSprite`, `HText` |
| Other | `HOffscreen`, `HScreenshot` |

Not ported: `HDrawablePool`, `HFlowField` and `HMovable`, which no example uses.

The examples that look the same every time are compared with the pictures on hypeframework.io, frame by frame. See `OriginalComparisonTests` to do that yourself.

## Changes

See the [changelog](CHANGELOG.md).

## Credits

HYPE_processing is maintained by [Joshua Davis](https://github.com/hype/), with contributions from James Cruz, [Benjamin Fox](https://github.com/tracerstar) and [Christopher Tino](https://github.com/christophertino).

## License

HYPE Swift is available under the BSD 3-Clause license, the same as HYPE_processing. See [LICENSE](LICENSE), which includes the original copyright notice.
