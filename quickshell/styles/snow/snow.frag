#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    float bleed;
    float radius;
    float tall;
    float under;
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

float up(float x) {
    float side = min(x, itemSize.x - x);
    float k = clamp((radius - side) / max(radius, 0.001), 0.0, 1.0);
    return sqrt(1.0 - k * k);
}

float shelf(float x) {
    return radius * (1.0 - up(x));
}

float pile(float x) {
    float at = x - 0.5 * itemSize.x + 4096.0;
    float n = 0.7 * noise(vec2(at / 19.0, 3.0)) + 0.3 * noise(vec2(at / 7.0, 11.0));
    float side = min(x, itemSize.x - x);
    float ends = smoothstep(0.2, 0.8, up(x)) * smoothstep(0.0, 5.0, side);
    return tall * ends * mix(0.48, 1.0, smoothstep(0.25, 0.7, n));
}

float crest(float x) {
    return shelf(x) - pile(x);
}

void main() {
    vec2 p = vec2(qt_TexCoord0.x * itemSize.x, qt_TexCoord0.y * itemSize.y - bleed);
    float top = crest(p.x);
    float slope = crest(p.x + 0.5) - crest(p.x - 0.5);
    float lean = shelf(p.x + 0.5) - shelf(p.x - 0.5);
    float over = clamp(0.5 + (p.y - top) / sqrt(1.0 + slope * slope), 0.0, 1.0);
    float down = clamp(0.5 + (shelf(p.x) + under - p.y) / sqrt(1.0 + lean * lean), 0.0, 1.0);
    float thick = pile(p.x);
    float body = over * down * smoothstep(0.0, 0.8, thick);
    float deep = clamp((p.y - top) / max(tall, 0.001), 0.0, 1.0);
    float grain = (hash(floor(p + 4096.0)) - 0.5) * 0.04;
    vec3 col = mix(face.rgb, dusk.rgb, 0.75 * deep * deep) - 0.05 * clamp(slope, -1.0, 1.0) + grain;
    fragColor = vec4(clamp(col, 0.0, 1.0) * body, body) * qt_Opacity;
}
