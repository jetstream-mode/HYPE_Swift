/// A point or direction in stage space: x grows right, y grows **down**, z grows toward the viewer.
public typealias HVector = SIMD3<Float>

// These follow Processing's `PVector` operation for operation, so that motion
// stays in step with the original sketches frame by frame. `simd_length` and
// `simd_normalize` may round differently, so they are avoided here.
extension HVector {
    var magnitudeSquared: Float { x * x + y * y + z * z }

    var magnitude: Float { magnitudeSquared.squareRoot() }

    var normalized: HVector {
        let m = magnitude
        return (m != 0 && m != 1) ? self / m : self
    }

    func limited(to maximum: Float) -> HVector {
        magnitudeSquared > maximum * maximum ? normalized * maximum : self
    }
}
