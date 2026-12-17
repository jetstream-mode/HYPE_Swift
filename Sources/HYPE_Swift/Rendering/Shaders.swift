/// The Metal shaders, compiled when first used. Kept as source so that apps
/// using the package do not need the Metal toolchain, a separate Xcode download.
enum Shaders {
    static let source = """
    #include <metal_stdlib>
    using namespace metal;

    struct Uniforms {
        float4x4 projection;
        float4 viewport;   // width and height in pixels, pixels per stage unit, -
    };

    // Processing's lights(): half ambient, half shining along -z in camera space.
    static float lightAmount(float3 normal) {
        return 0.5 + 0.5 * max(0.0, normal.z);
    }

    // Transforms a normal correctly even when the matrix scales unevenly.
    static float3 transformNormal(float4x4 m, float3 n) {
        float3 a = m[0].xyz, b = m[1].xyz, c = m[2].xyz;
        float3 bc = cross(b, c);
        float3 result = bc * n.x + cross(c, a) * n.y + cross(a, b) * n.z;
        return normalize(dot(a, bc) < 0 ? -result : result);
    }

    // MARK: Rectangles

    struct RectInstance {
        float4x4 transform;
        float4 centerAndHalfSize;
        float4 radii;      // top left, top right, bottom right, bottom left
        float4 fill;
        float4 stroke;
        float4 options;    // stroke width, lit, -, -
    };

    struct RectVertex {
        float4 position [[position]];
        float2 point;      // relative to the center
        float2 halfSize [[flat]];
        float4 radii [[flat]];
        float4 fill [[flat]];
        float4 stroke [[flat]];
        float strokeWidth [[flat]];
    };

    vertex RectVertex rectVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                 const device RectInstance *instances [[buffer(0)]],
                                 constant Uniforms &u [[buffer(1)]]) {
        const device RectInstance &r = instances[iid];
        float2 corner = float2(vid & 1, vid >> 1) * 2 - 1;

        // Leave room for the outer half of the stroke and for the soft edge.
        float2 halfSize = r.centerAndHalfSize.zw;
        float2 point = corner * (halfSize + r.options.x / 2 + 1 / u.viewport.z);
        float4 eye = r.transform * float4(r.centerAndHalfSize.xy + point, 0, 1);

        float light = 1;
        if (r.options.y > 0) {
            float3 normal = transformNormal(r.transform, float3(0, 0, 1));
            light = lightAmount(dot(normal, eye.xyz) > 0 ? -normal : normal);
        }

        RectVertex out;
        out.position = u.projection * eye;
        out.point = point;
        out.halfSize = halfSize;
        out.radii = r.radii;
        out.fill = float4(r.fill.rgb * light, r.fill.a);
        out.stroke = r.stroke;
        out.strokeWidth = r.options.x;
        return out;
    }

    // Distance from a point to the curve that rounds a corner of radius 1.
    // Like Processing, and unlike a circle, that is a quadratic curve from
    // (1, 0) to (0, 1) with its control point in the corner, at (0, 0).
    static float cornerDistance(float2 p) {
        // The curve is ((1-t)^2, t^2). Its nearest point solves a cubic in t;
        // with s = t - 1/2 that is s^3 + k s + m = 0.
        float k = 0.75 - (p.x + p.y) / 2;
        float m = (p.x - p.y) / 4;
        float h = m * m / 4 + k * k * k / 27;
        float3 s;
        if (h >= 0) {
            float root = sqrt(h);
            float2 c = float2(root, -root) - m / 2;
            float2 cubeRoots = sign(c) * pow(abs(c), 1.0 / 3.0);
            s = cubeRoots.x + cubeRoots.y;
        } else {
            float size = 2 * sqrt(-k / 3);
            float angle = acos(clamp(3 * m / (k * size), -1.0, 1.0)) / 3;
            s = size * cos(angle - float3(0, 2, 4) * M_PI_F / 3);
        }
        float3 t = saturate(s + 0.5);
        float3 dx = (1 - t) * (1 - t) - p.x;
        float3 dy = t * t - p.y;
        float3 squares = dx * dx + dy * dy;
        return sqrt(min(squares.x, min(squares.y, squares.z)));
    }

    // Signed distance to the edge, negative inside. `q` is how far a point
    // is past the straight edges of its nearest corner.
    static float rectDistance(float2 q, float radius) {
        if (radius > 0 && q.x > -radius && q.y > -radius) {
            float2 c = -q / radius;
            float difference = c.x - c.y;
            bool inside = all(c > 0) && difference * difference - 2 * (c.x + c.y) + 1 < 0;
            return cornerDistance(c) * (inside ? -radius : radius);
        }
        return max(q.x, q.y);
    }

    fragment float4 rectFragment(RectVertex in [[stage_in]]) {
        float2 p = in.point;
        float radius = p.y < 0 ? (p.x < 0 ? in.radii.x : in.radii.y)
                               : (p.x < 0 ? in.radii.w : in.radii.z);

        float d = rectDistance(abs(p) - in.halfSize, radius);
        float pixel = max(length(float2(dfdx(d), dfdy(d))), 1e-6);
        float4 color = in.fill * saturate(0.5 - d / pixel);
        if (in.strokeWidth > 0) {
            float4 stroke = in.stroke * saturate(0.5 - (abs(d) - in.strokeWidth / 2) / pixel);
            color = stroke + color * (1 - stroke.a);
        }
        if (color.a <= 0) discard_fragment();
        return color;
    }

    // MARK: Boxes

    struct BoxInstance {
        float4x4 transform;
        float4 center;     // xyz, lit
        float4 size;
        float4 fill;
    };

    struct ColorVertex {
        float4 position [[position]];
        float4 color [[flat]];
    };

    constant float2 quadCorners[6] = {
        {-1, -1}, {1, -1}, {1, 1}, {-1, -1}, {1, 1}, {-1, 1}
    };

    vertex ColorVertex boxVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                 const device BoxInstance *instances [[buffer(0)]],
                                 constant Uniforms &u [[buffer(1)]]) {
        const device BoxInstance &b = instances[iid];
        uint face = vid / 6;
        uint axis = face / 2;
        float side = (face & 1) ? 1 : -1;
        float2 corner = quadCorners[vid % 6];

        float3 normal = 0, point;
        normal[axis] = side;
        point[axis] = side;
        point[(axis + 1) % 3] = corner.x;
        point[(axis + 2) % 3] = corner.y;

        float4 eye = b.transform * float4(b.center.xyz + point * b.size.xyz / 2, 1);
        float light = b.center.w > 0 ? lightAmount(transformNormal(b.transform, normal)) : 1;

        ColorVertex out;
        out.position = u.projection * eye;
        out.color = float4(b.fill.rgb * light, b.fill.a);
        return out;
    }

    // MARK: Lines

    struct LineInstance {
        float4 start;      // camera space; w holds the width
        float4 end;
        float4 color;
    };

    vertex ColorVertex lineVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                  const device LineInstance *instances [[buffer(0)]],
                                  constant Uniforms &u [[buffer(1)]]) {
        const device LineInstance &l = instances[iid];
        // Slightly nearer to the camera, so that outlines win from the faces they are on.
        float4 a = u.projection * float4(l.start.xyz * 0.999, 1);
        float4 b = u.projection * float4(l.end.xyz * 0.999, 1);
        float4 p = (vid >> 1) ? b : a;

        float2 direction = (b.xy * a.w - a.xy * b.w) * u.viewport.xy;
        float len = length(direction);
        float2 normal = len > 0 ? float2(-direction.y, direction.x) / len : float2(0);
        float halfWidth = l.start.w * u.viewport.z / 2;
        p.xy += normal * ((vid & 1) ? halfWidth : -halfWidth) * 2 / u.viewport.xy * p.w;

        ColorVertex out;
        out.position = p;
        out.color = l.color;
        return out;
    }

    fragment float4 colorFragment(ColorVertex in [[stage_in]]) {
        return in.color;
    }
    """
}
