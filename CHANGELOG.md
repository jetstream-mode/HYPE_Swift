# Changelog

## 2.1.0 (2026-12-17)

First release: a port of [HYPE_processing](https://github.com/hype/hype_processing) 2.1.0 to Swift, for iOS and iPadOS 17 and later.

- All behaviors, layouts, colorists and drawables that the original examples use.
- An example app with all 285 examples, each in SwiftUI and UIKit.
- `HOffscreen` runs a sketch without a view and draws each frame into a Metal texture of your own, in your own command buffer. Steps never wait for the GPU; `HOffscreen.prepare()` builds the shaders off the main thread.
- Not ported: `HDrawablePool`, `HFlowField` and `HMovable`.
