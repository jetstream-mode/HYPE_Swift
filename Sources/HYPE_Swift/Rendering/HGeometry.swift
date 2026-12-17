import Foundation
import Metal
import simd

/// A corner of a triangle. Laid out like `MeshVertexIn` in Shaders.swift.
struct MeshVertex: Sendable {
    var position: SIMD4<Float>
    var normal: SIMD4<Float>
    /// Multiplies the color of the whole shape. Premultiplied.
    var color: SIMD4<Float> = SIMD4(repeating: 1)
    var uv: SIMD4<Float> = .zero

    init(_ position: HVector, normal: HVector = [0, 0, 1], uv: SIMD2<Float> = .zero, color: SIMD4<Float> = SIMD4(repeating: 1)) {
        self.position = SIMD4(position.x, position.y, position.z, 1)
        self.normal = SIMD4(normal.x, normal.y, normal.z, 0)
        self.color = color
        self.uv = SIMD4(uv.x, uv.y, 0, 0)
    }
}

/// Triangles that stay the same from frame to frame, so that the GPU can keep them.
/// Shapes that share one are drawn together.
final class HGeometry: @unchecked Sendable {
    let vertices: [MeshVertex]
    private let lock = NSLock()
    private var uploaded: (any MTLBuffer)?

    init(_ vertices: [MeshVertex]) {
        self.vertices = vertices
    }

    var buffer: (any MTLBuffer)? {
        lock.withLock {
            if uploaded == nil, !vertices.isEmpty {
                uploaded = vertices.withUnsafeBytes {
                    HRenderer.shared.device.makeBuffer(bytes: $0.baseAddress!, length: $0.count)
                }
            }
            return uploaded
        }
    }
}

extension HGeometry {
    /// A square from (0, 0) to (1, 1), for images.
    static func makeUnitSquare() -> HGeometry {
        func corner(_ x: Float, _ y: Float) -> MeshVertex { MeshVertex([x, y, 0], uv: [x, y]) }
        return HGeometry([
            corner(0, 0), corner(1, 0), corner(1, 1), corner(0, 0), corner(1, 1), corner(0, 1)
        ])
    }

    /// The sides of a cube of size 1 around the origin, in the order of `HBox.Side.allCases`.
    static func makeCubeSides() -> [HGeometry] {
        // Each side: its top left corner as seen from outside, then the directions of x and y in its picture.
        let sides: [(HVector, HVector, HVector)] = [
            ([-1, -1, 1], [1, 0, 0], [0, 1, 0]),   // front
            ([1, -1, -1], [-1, 0, 0], [0, 1, 0]),  // back
            ([-1, -1, -1], [1, 0, 0], [0, 0, 1]),  // top
            ([-1, 1, 1], [1, 0, 0], [0, 0, -1]),   // bottom
            ([-1, -1, -1], [0, 0, 1], [0, 1, 0]),  // left
            ([1, -1, 1], [0, 0, -1], [0, 1, 0])    // right
        ]
        return sides.map { origin, right, down in
            // y points down, so this is the direction out of the cube.
            let normal = simd_cross(right, down)
            func corner(_ u: Float, _ v: Float) -> MeshVertex {
                MeshVertex(origin / 2 + right * u + down * v, normal: normal, uv: [u, v])
            }
            return HGeometry([
                corner(0, 0), corner(1, 0), corner(1, 1), corner(0, 0), corner(1, 1), corner(0, 1)
            ])
        }
    }

    /// A sphere of radius 1 and, for its outline, the lines between its corners.
    static func makeSphere(detail: Int) -> (geometry: HGeometry, edges: [(HVector, HVector)]) {
        let detail = max(detail, 3)
        // Like Processing: `detail` points around, and half as many steps from pole to pole.
        let rings = max(detail, 2)
        func point(_ ring: Int, _ step: Int) -> HVector {
            let down = Float(ring) / Float(rings) * .pi
            let around = Float(step % detail) / Float(detail) * 2 * .pi
            return [cos(around) * sin(down), -cos(down), sin(around) * sin(down)]
        }
        var vertices: [MeshVertex] = []
        var edges: [(HVector, HVector)] = []
        for ring in 0..<rings {
            for step in 0..<detail {
                let (a, b) = (point(ring, step), point(ring, step + 1))
                let (c, d) = (point(ring + 1, step), point(ring + 1, step + 1))
                if ring > 0 {
                    vertices += [a, b, d].map { MeshVertex($0, normal: $0) }
                    edges.append((a, b))
                }
                if ring < rings - 1 {
                    vertices += [a, d, c].map { MeshVertex($0, normal: $0) }
                    edges.append((a, d))
                }
                edges.append((a, c))
            }
        }
        return (HGeometry(vertices), edges)
    }
}
