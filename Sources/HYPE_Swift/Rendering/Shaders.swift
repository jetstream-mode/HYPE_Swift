/// The Metal shaders, compiled when first used. Kept as source so that apps
/// using the package do not need the Metal toolchain, a separate Xcode download.
enum Shaders {
    static let source = """
    #include <metal_stdlib>
    using namespace metal;

    struct Uniforms {
        float4x4 projection;
        float4 viewport;   // width and height in pixels, pixels per stage unit, camera distance (0 without perspective)
    };

    // Shapes at the same depth cover each other in drawing order. That needs the very same
    // depth from every kind of shape, down to the last bit, so all of them get it from here.
    static float4 project(float3 eye, constant Uniforms &u) {
        float4 result = u.projection * float4(eye, 1);
        result.z = u.projection[2].z * eye.z + u.projection[3].z;
        return result;
    }

    // MARK: Lights

    struct Light {
        float4 position;   // camera space; w is 1 for a point light and 0 for a direction toward the light
        float4 color;
        float4 falloff;    // constant, linear, quadratic
    };

    struct LightSet {
        float4 ambient;    // w holds the number of lights, or -1 when the lights are off
        Light lights[8];
    };

    static float3 lightAmount(float3 eye, float3 normal, constant LightSet &set) {
        if (set.ambient.w < 0) return 1;
        float3 total = set.ambient.rgb;
        for (int i = 0; i < int(set.ambient.w); i++) {
            constant Light &light = set.lights[i];
            float3 direction = light.position.xyz - eye * light.position.w;
            float distance = length(direction);
            float falloff = 1;
            if (light.position.w > 0) {
                falloff = 1 / dot(light.falloff.xyz, float3(1, distance, distance * distance));
            }
            total += light.color.rgb * falloff * max(0.0, dot(normal, direction / max(distance, 1e-6)));
        }
        return total;
    }

    // Transforms a normal correctly even when the matrix scales unevenly.
    static float3 transformNormal(float4x4 m, float3 n) {
        float3 a = m[0].xyz, b = m[1].xyz, c = m[2].xyz;
        float3 bc = cross(b, c);
        float3 result = bc * n.x + cross(c, a) * n.y + cross(a, b) * n.z;
        float size = length(result);
        if (size <= 0) return float3(0, 0, 1);
        return (dot(a, bc) < 0 ? -result : result) / size;
    }

    static float3 facingViewer(float3 normal, float3 eye, constant Uniforms &u) {
        float away = u.viewport.w > 0 ? dot(normal, eye) : -normal.z;
        return away > 0 ? -normal : normal;
    }

    // MARK: Rectangles and ellipses

    struct RectInstance {
        float4x4 transform;
        float4 centerAndHalfSize;
        float4 radii;      // top left, top right, bottom right, bottom left
        float4 fill;
        float4 stroke;
        float4 options;    // stroke width, 1 for an ellipse, -, -
    };

    struct RectVertex {
        float4 position [[position, invariant]];
        float2 point;      // relative to the center
        float3 light;
        float2 halfSize [[flat]];
        float4 radii [[flat]];
        float4 fill [[flat]];
        float4 stroke [[flat]];
        float strokeWidth [[flat]];   // in pixels
        float isEllipse [[flat]];
    };

    vertex RectVertex rectVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                 const device RectInstance *instances [[buffer(0)]],
                                 constant Uniforms &u [[buffer(1)]],
                                 constant LightSet &lights [[buffer(2)]]) {
        const device RectInstance &r = instances[iid];
        float2 corner = float2(vid & 1, vid >> 1) * 2 - 1;

        // Leave room for the outer half of the stroke and for the soft edge. Both have a
        // fixed size on screen, so far away or tilted they take more of the shape's own units.
        float2 halfSize = r.centerAndHalfSize.zw;
        float4 plainEye = r.transform * float4(r.centerAndHalfSize.xy + corner * halfSize, 0, 1);
        float away = u.viewport.w > 0 ? max(-plainEye.z / u.viewport.w, 0.01) : 1;
        float2 lengths = max(float2(length(r.transform[0].xyz), length(r.transform[1].xyz)), 1e-6);
        float2 tilt = float2(r.transform[0].z, r.transform[1].z) / lengths;
        float2 unitsPerPixel = away / u.viewport.z / lengths / max(sqrt(saturate(1 - tilt * tilt)), 0.15);
        float2 point = corner * (halfSize + (r.options.x * u.viewport.z / 2 + 1) * unitsPerPixel);
        float4 eye = r.transform * float4(r.centerAndHalfSize.xy + point, 0, 1);

        RectVertex out;
        out.position = project(eye.xyz, u);
        out.point = point;
        out.light = 1;
        if (lights.ambient.w >= 0) {
            float3 normal = facingViewer(transformNormal(r.transform, float3(0, 0, 1)), eye.xyz, u);
            out.light = lightAmount(eye.xyz, normal, lights);
        }
        out.halfSize = halfSize;
        out.radii = r.radii;
        out.fill = r.fill;
        out.stroke = r.stroke;
        out.strokeWidth = r.options.x * u.viewport.z;
        out.isEllipse = r.options.y;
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

    static float ellipseDistance(float2 p, float2 radii) {
        if (radii.x == radii.y) return length(p) - radii.x;
        radii = max(radii, 1e-4);
        float a = length(p / radii);
        float b = length(p / (radii * radii));
        return b > 0 ? a * (a - 1) / b : -min(radii.x, radii.y);
    }

    fragment float4 rectFragment(RectVertex in [[stage_in]]) {
        float2 p = in.point;
        float radius = p.y < 0 ? (p.x < 0 ? in.radii.x : in.radii.y)
                               : (p.x < 0 ? in.radii.w : in.radii.z);

        float d = in.isEllipse > 0 ? ellipseDistance(p, in.halfSize) : rectDistance(abs(p) - in.halfSize, radius);
        // How much the distance changes per pixel. Right on the diagonal of a corner that can
        // come out as nothing. Then it is what a pixel spans.
        float pixel = length(float2(dfdx(d), dfdy(d)));
        float span = min(length(dfdx(p)), length(dfdy(p)));
        pixel = max(pixel < span / 2 ? span : pixel, 1e-6);
        float4 color = float4(in.fill.rgb * in.light, in.fill.a) * saturate(0.5 - d / pixel);
        if (in.strokeWidth > 0) {
            float4 stroke = in.stroke * saturate(0.5 - abs(d) / pixel + in.strokeWidth / 2);
            color = stroke + color * (1 - stroke.a);
        }
        if (color.a <= 0) discard_fragment();
        return color;
    }

    // MARK: Meshes

    struct MeshVertexIn {
        float4 position;
        float4 normal;
        float4 color;      // multiplies the color of the instance
        float4 uv;
    };

    struct MeshInstance {
        float4x4 transform;
        float4 color;
        float4 options;    // 1 if textured, 1 if seen from both sides, 1 if the texture's colors still need its alpha, -
    };

    struct MeshVertex {
        float4 position [[position, invariant]];
        float4 color;
        float2 uv;
        float2 options [[flat]];
    };

    vertex MeshVertex meshVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                 const device MeshInstance *instances [[buffer(0)]],
                                 constant Uniforms &u [[buffer(1)]],
                                 constant LightSet &lights [[buffer(2)]],
                                 const device MeshVertexIn *vertices [[buffer(3)]]) {
        const device MeshInstance &m = instances[iid];
        const device MeshVertexIn &v = vertices[vid];
        float4 eye = m.transform * float4(v.position.xyz, 1);

        float3 light = 1;
        if (lights.ambient.w >= 0) {
            float3 normal = transformNormal(m.transform, v.normal.xyz);
            if (m.options.y > 0) normal = facingViewer(normal, eye.xyz, u);
            light = lightAmount(eye.xyz, normal, lights);
        }
        float4 color = m.color * v.color;

        MeshVertex out;
        out.position = project(eye.xyz, u);
        out.color = float4(color.rgb * light, color.a);
        out.uv = v.uv.xy;
        out.options = m.options.xz;
        return out;
    }

    fragment float4 meshFragment(MeshVertex in [[stage_in]],
                                 texture2d<float> image [[texture(0)]],
                                 sampler imageSampler [[sampler(0)]]) {
        float4 color = in.color;
        if (in.options.x > 0) {
            float4 texel = image.sample(imageSampler, in.uv);
            if (in.options.y > 0) texel.rgb *= texel.a;
            color *= texel;
        }
        // Like in Processing, a see-through part of an image still covers what is drawn behind it later.
        return color;
    }

    // MARK: Lines

    struct ColorVertex {
        float4 position [[position, invariant]];
        float4 color [[flat]];
    };

    struct LineInstance {
        float4 start;      // camera space; w holds the width
        float4 end;        // w holds how much to pull the line toward the camera
        float4 color;
    };

    static float2 pixelOffset(float4 from, float4 to, constant Uniforms &u) {
        return (to.xy * from.w - from.xy * to.w) * u.viewport.xy;
    }

    static float4 projectLinePoint(float3 point, float pull, constant Uniforms &u) {
        // Only the depth changes. Computing x and y from the moved point too would round them differently.
        float4 result = project(point, u);
        float4 pulled = project(u.viewport.w > 0 ? point * pull : float3(point.xy, point.z * pull), u);
        result.z = pull == 1 ? result.z : pulled.z * result.w / pulled.w;
        return result;
    }

    vertex ColorVertex lineVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                  const device LineInstance *instances [[buffer(0)]],
                                  constant Uniforms &u [[buffer(1)]]) {
        const device LineInstance &l = instances[iid];
        float4 a = projectLinePoint(l.start.xyz, l.end.w, u);
        float4 b = projectLinePoint(l.end.xyz, l.end.w, u);
        float4 p = (vid >> 1) ? b : a;

        float2 direction = pixelOffset(a, b, u);
        float len = length(direction);
        float2 normal = len > 0 ? float2(-direction.y, direction.x) / len : float2(0);
        float halfWidth = l.start.w * u.viewport.z / 2;
        p.xy += normal * ((vid & 1) ? halfWidth : -halfWidth) * 2 / u.viewport.xy * p.w;

        ColorVertex out;
        out.position = p;
        out.color = l.color;
        return out;
    }

    // Fills the gap on the outside of the corner between two lines.
    struct JoinInstance {
        float4 before;     // camera space
        float4 corner;     // w holds the width
        float4 after;      // w holds how much to pull the corner toward the camera
        float4 color;
    };

    vertex ColorVertex joinVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                  const device JoinInstance *instances [[buffer(0)]],
                                  constant Uniforms &u [[buffer(1)]]) {
        const device JoinInstance &j = instances[iid];
        float4 a = projectLinePoint(j.before.xyz, j.after.w, u);
        float4 b = projectLinePoint(j.corner.xyz, j.after.w, u);
        float4 c = projectLinePoint(j.after.xyz, j.after.w, u);
        float2 first = pixelOffset(a, b, u);
        float2 second = pixelOffset(b, c, u);
        float4 p = b;
        if (vid > 0 && length(first) > 0 && length(second) > 0) {
            first = normalize(first);
            second = normalize(second);
            float side = first.x * second.y - first.y * second.x > 0 ? -1 : 1;
            float2 direction = vid == 1 ? first : second;
            float halfWidth = j.corner.w * u.viewport.z / 2;
            p.xy += float2(-direction.y, direction.x) * side * halfWidth * 2 / u.viewport.xy * p.w;
        }
        ColorVertex out;
        out.position = p;
        out.color = j.color;
        return out;
    }

    fragment float4 colorFragment(ColorVertex in [[stage_in]]) {
        return in.color;
    }

    // MARK: Fading a canvas

    vertex ColorVertex fadeVertex(uint vid [[vertex_id]], constant float4 &amount [[buffer(0)]]) {
        ColorVertex out;
        out.position = float4(float2(vid & 1, vid >> 1) * 2 - 1, 0, 1);
        out.color = amount;
        return out;
    }
    """
}
