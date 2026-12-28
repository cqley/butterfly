#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    float lip;
    float radius;
    float under;
    float sag;
    float lift;
    float glow;
    float count;
    float clock;
    vec4 wire;
    vec4 toneA;
    vec4 toneB;
    vec4 toneC;
    vec4 toneD;
};

float rim(float x) {
    float side = min(x, itemSize.x - x);
    float k = clamp((radius - side) / max(radius, 0.001), 0.0, 1.0);
    return -radius * (1.0 - sqrt(1.0 - k * k));
}

float cord(float x, float inset, float swag) {
    float at = clamp((x - inset) / swag, 0.0, 0.5 * count - 0.001);
    float j = floor(at);
    float u = at - j;
    float a = rim(inset + j * swag);
    float b = rim(inset + (j + 1.0) * swag);
    return mix(a, b, u) - under + (sag + under) * 4.0 * u * (1.0 - u);
}

vec3 tone(float i) {
    float k = mod(i, 4.0);
    if (k < 0.5) return toneA.rgb;
    if (k < 1.5) return toneB.rgb;
    if (k < 2.5) return toneC.rgb;
    return toneD.rgb;
}

void main() {
    vec2 p = vec2(qt_TexCoord0.x * itemSize.x, qt_TexCoord0.y * itemSize.y - lip);
    float inset = max(6.0, 0.4 * radius);
    float swag = 2.0 * (itemSize.x - 2.0 * inset) / count;
    float pitch = 0.5 * swag;
    vec2 q = vec2(p.x, p.y + lift);

    float lean = cord(q.x + 0.5, inset, swag) - cord(q.x - 0.5, inset, swag);
    float off = abs(q.y - cord(q.x, inset, swag)) / sqrt(1.0 + lean * lean);
    float span = step(inset, q.x) * step(q.x, itemSize.x - inset);
    float line = clamp(1.0 - off, 0.0, 1.0) * span;
    vec4 col = vec4(wire.rgb, 1.0) * line;

    vec4 halo = vec4(0.0);
    float near = floor((q.x - inset) / pitch);
    for (int n = -1; n <= 1; n++) {
        float i = near + float(n);
        if (i < 0.0 || i > count - 0.5)
            continue;
        float x = inset + (i + 0.5) * pitch;
        float y = cord(x, inset, swag);
        float beat = 4.0 + mod(i * 2.0, 3.0);
        float level = 0.5 + 0.5 * sin(clock * beat + i * 2.4);
        vec3 ink = tone(i);
        vec2 d = q - vec2(x, y + 4.5);
        float r = length(d);
        float g = exp(-r * r / (0.18 * glow * glow)) * smoothstep(glow, 0.6 * glow, r) * mix(0.12, 0.6, level);
        halo += vec4(ink * g, 0.55 * g);

        vec2 c = abs(q - vec2(x, y + 1.0)) - vec2(1.0, 1.0);
        float cap = clamp(0.5 - max(c.x, c.y), 0.0, 1.0);
        col = mix(col, vec4(wire.rgb, 1.0), cap);

        float wide = d.y < 0.0 ? 2.0 : 2.0 * sqrt(max(0.0, 1.0 - 0.35 * d.y / 2.8));
        float e = (length(d / vec2(wide, 2.8)) - 1.0) * 2.0;
        float bulb = clamp(0.5 - e, 0.0, 1.0);
        vec3 lit = mix(ink * 0.62, mix(ink, vec3(1.0), 0.45 * exp(-r * r / 2.5)), level);
        col = mix(col, vec4(lit, 1.0), bulb);
    }
    halo = min(halo, vec4(1.0));
    col = col + halo * (1.0 - 0.8 * col.a);
    col = vec4(min(col.rgb, vec3(1.0)), min(col.a, 1.0));

    float tilt = rim(p.x + 0.5) - rim(p.x - 0.5);
    float below = clamp(0.5 + (p.y - rim(p.x) + under) / sqrt(1.0 + tilt * tilt), 0.0, 1.0);
    fragColor = col * below * qt_Opacity;
}
