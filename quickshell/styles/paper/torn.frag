#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    vec2 origin;
    vec2 tear;
    vec2 throwBy;
    float bleed;
    float soft;
    float shade;
    float crease;
    vec4 face;
    vec4 dusk;
};

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = p - i;
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
               mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float rip(float t, float seed) {
    float n = 0.55 * noise(vec2(t / 17.0, seed)) + 0.3 * noise(vec2(t / 5.0, seed + 7.0)) + 0.15 * noise(vec2(t / 1.7, seed + 13.0));
    return clamp((n - 0.2) / 0.6, 0.0, 1.0);
}

float sheet(vec2 p, vec2 size) {
    vec2 at = p + origin;
    vec2 lo = tear * vec2(rip(at.y, 3.0), rip(at.x, 21.0));
    vec2 hi = size - tear * vec2(rip(at.y, 43.0), rip(at.x, 67.0));
    vec2 q = max(lo - p, p - hi) + 1.5;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 1.5;
}

void main() {
    vec2 size = itemSize - 2.0 * bleed;
    vec2 p = qt_TexCoord0 * itemSize - bleed;
    vec2 at = p + origin;
    float depth = min(min(p.x, size.x - p.x), min(p.y, size.y - p.y));
    bool edge = depth < max(tear.x, tear.y) + 5.0;
    float d = edge ? sheet(p, size) : -99.0;
    float body = clamp(0.5 - d, 0.0, 1.0);
    float far = 0.0;
    float near = 0.0;
    if (body < 1.0) {
        far = 1.0 - smoothstep(-soft, soft, sheet(p - throwBy, size));
        near = 1.0 - smoothstep(-1.5, 2.0, sheet(p - 0.3 * throwBy, size));
    }
    float drop = shade * max(far, 0.75 * near);

    float pulp = noise(at / 1.3) * 0.5 + noise(at / 3.1 + 19.0) * 0.3 + noise(at / 9.0 + 41.0) * 0.2;
    float slope = noise(at / 2.2 + 5.0) - noise((at + vec2(1.2, 1.2)) / 2.2 + 5.0);
    float cloud = noise(at / 70.0 + 3.0) - 0.5;
    float fold = noise(vec2(at.x + 0.4 * at.y, at.y * 0.35) / 6.0) - noise(vec2(at.x + 0.4 * at.y + 2.0, at.y * 0.35) / 6.0);
    float luma = dot(face.rgb / max(face.a, 0.001), vec3(0.299, 0.587, 0.114));
    float tone = (pulp - 0.5) * 0.07 + slope * 0.032 + cloud * 0.035 + fold * crease;
    tone *= mix(1.9, 1.0, smoothstep(0.2, 0.7, luma));

    float torn = min(1.0, min(tear.x, tear.y));
    float width = 1.1 + 1.9 * noise(at / 3.5 + 77.0);
    float rim = torn * (1.0 - smoothstep(width - 0.7, width + 0.7, -d));
    float lip = torn * (1.0 - smoothstep(0.0, 1.6, abs(-d - width - 0.9)));
    vec3 ink = face.rgb / max(face.a, 0.001);
    vec3 col = ink * (1.0 + tone);
    col *= 1.0 - 0.07 * lip;
    col = mix(col, mix(ink, vec3(1.0), mix(0.12, 0.5, smoothstep(0.2, 0.8, luma))) * (0.96 + 0.08 * pulp), rim * 0.75);
    float under = edge ? clamp(sheet(p + vec2(0.7, 1.0), size) - d, 0.0, 1.0) : 1.0;
    col *= 1.0 - 0.13 * (1.0 - under) * (1.0 - smoothstep(0.0, 1.4, -d));

    float a = body * face.a;
    float s = drop * (1.0 - body);
    fragColor = vec4(clamp(col, 0.0, 1.0) * a + dusk.rgb * s, a + s) * qt_Opacity;
}
