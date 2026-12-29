#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    vec4 shape;
    vec2 itemPos;
    vec2 itemScale;
    vec4 sharpMap;
    vec4 softMap;
    vec2 softTexel;
    float radius;
    float topRadius;
    float ear;
    float lift;
    float rim;
    float bend;
    float spread;
    float angle;
    float light;
    float edge;
    float halo;
    float shade;
    vec4 tint;
};
layout(binding = 1) uniform sampler2D sharp;
layout(binding = 2) uniform sampler2D soft;

const float PI = 3.14159265;

float rbox(vec2 p, vec2 h, float r) {
    vec2 q = abs(p) - h + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float sbox(vec2 p, vec2 a, vec2 b) {
    vec2 c = (a + b) * 0.5;
    vec2 q = abs(p - c) - (b - a) * 0.5;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
}

float field(vec2 p) {
    vec2 a = shape.xy - vec2(0.0, lift);
    vec2 b = shape.xy + shape.zw;
    vec2 c = (a + b) * 0.5;
    vec2 h = (b - a) * 0.5;
    vec2 v = p - c;
    float r = p.y < shape.y + shape.w * 0.5 ? topRadius : radius;
    float d = rbox(v, h, min(r, min(shape.z, shape.w) * 0.5));
    if (ear > 0.0) {
        float l = shape.x;
        float rr = shape.x + shape.z;
        float t = shape.y;
        float wl = max(sbox(p, vec2(l - ear, a.y - 1.0), vec2(l + ear + 2.0, t + ear)), ear - length(p - vec2(l - ear, t + ear)));
        float wr = max(sbox(p, vec2(rr - ear - 2.0, a.y - 1.0), vec2(rr + ear, t + ear)), ear - length(p - vec2(rr + ear, t + ear)));
        d = min(d, min(wl, wr));
    }
    return d;
}

float cov(float x) {
    return smoothstep(0.7, -0.7, x);
}

vec3 cubic(vec2 uv) {
    vec2 x = uv / softTexel - 0.5;
    vec2 i = floor(x);
    vec2 f = x - i;
    vec2 g = 1.0 - f;
    vec2 w0 = g * g * g / 6.0;
    vec2 w1 = (4.0 - 6.0 * f * f + 3.0 * f * f * f) / 6.0;
    vec2 w3 = f * f * f / 6.0;
    vec2 w2 = 1.0 - w0 - w1 - w3;
    vec2 a = w0 + w1;
    vec2 b = w2 + w3;
    vec2 p = (i - 0.5 + w1 / a) * softTexel;
    vec2 q = (i + 1.5 + w3 / b) * softTexel;
    return (texture(soft, vec2(p.x, p.y)).rgb * a.x + texture(soft, vec2(q.x, p.y)).rgb * b.x) * a.y
         + (texture(soft, vec2(p.x, q.y)).rgb * a.x + texture(soft, vec2(q.x, q.y)).rgb * b.x) * b.y;
}

vec3 frost(vec2 s) {
    vec2 uv = s * softMap.xy + softMap.zw;
    vec2 o = softTexel * 1.2;
    vec3 c = cubic(uv) * 2.0;
    c += cubic(uv + o * vec2(1.0, 1.0));
    c += cubic(uv + o * vec2(-1.0, 1.0));
    c += cubic(uv + o * vec2(1.0, -1.0));
    c += cubic(uv + o * vec2(-1.0, -1.0));
    return c / 6.0;
}

vec3 clear(vec2 s) {
    return texture(sharp, s * sharpMap.xy + sharpMap.zw).rgb;
}

float bright(vec2 s) {
    vec3 c = texture(soft, s * softMap.xy + softMap.zw).rgb;
    return smoothstep(0.8, 0.97, dot(c, vec3(0.2126, 0.7152, 0.0722)));
}

vec3 prism(float t) {
    vec3 c = mix(vec3(0.5, 0.7, 1.0), vec3(1.0, 0.76, 0.52), smoothstep(-1.0, 1.0, t));
    return mix(c, vec3(1.0), exp(-t * t * 6.0));
}

void main() {
    vec2 p = qt_TexCoord0 * itemSize;
    float d = field(p);
    float inside = cov(d);
    float ring = (1.0 - inside) * exp(-max(d, 0.0) / max(halo, 0.1)) * smoothstep(-0.7, 0.7, d);
    if (inside <= 0.0 && ring <= 0.002) {
        fragColor = vec4(0.0);
        return;
    }

    float day = bright(itemPos + p * itemScale);
    vec3 col = vec3(0.0);
    if (inside > 0.0) {
        vec2 n = normalize(vec2(field(p + vec2(0.5, 0.0)) - field(p - vec2(0.5, 0.0)),
                                field(p + vec2(0.0, 0.5)) - field(p - vec2(0.0, 0.5))) + 1e-6);
        float e = clamp(1.0 + d / rim, 0.0, 1.0);
        float k = e * e * e;

        vec2 c = shape.xy + shape.zw * 0.5;
        vec2 h = max(shape.zw * 0.5, vec2(1.0));
        vec2 v = p - c;
        vec2 at = c + v * (1.0 - 0.04 * bend) + n * k * rim * 1.3 * bend;
        vec2 s = itemPos + at * itemScale;
        vec2 ca = n * k * spread * itemScale;

        vec3 body = frost(s);
        vec3 lens = vec3(clear(s + ca).r, clear(s).g, clear(s - ca).b);
        col = mix(body, mix(lens, body, 0.35), k * 0.6);
        col = mix(col, tint.rgb, tint.a * (1.0 - 0.5 * k));

        float ang = atan(v.x / h.x, -v.y / h.y);
        float rel = mod(ang - angle + PI, 2.0 * PI) - PI;
        float face = exp(-rel * rel * 2.2);
        float far = mod(ang - angle, 2.0 * PI) - PI;
        float back = exp(-far * far * 3.0) * 0.3;
        float lit = exp(-pow((d + 1.1) / 0.85, 2.0));
        float glow = exp(d / 4.0) * 0.3;
        col += (prism(rel / 1.1) * (lit + glow) * face + prism(-far / 1.1) * lit * back) * light;

        float hair = exp(-pow((d + 0.6) / 0.6, 2.0));
        col = mix(col, mix(vec3(1.0), col * 0.85, day), edge * (1.0 + day) * hair);
        col = clamp(col, 0.0, 1.0);
    }

    fragColor = (vec4(col * inside, inside) + vec4(0.0, 0.0, 0.0, ring * shade * (1.0 + 0.5 * day))) * qt_Opacity;
}
