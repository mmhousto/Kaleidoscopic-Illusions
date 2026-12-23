// Shared code for every illusion shader in Assets/Resources/Illusions.
// An illusion defines: float3 illusion(float2 p, float t), then uses KI_PASS.
//   p: centred coordinates, [-1, 1] across the shorter screen side
//   t: seconds, driven from C# so "gentle motion" can slow it down
// Safety rule: no part of the image may flash more than three times a second.
#ifndef KI_COMMON_INCLUDED
#define KI_COMMON_INCLUDED
#include "UnityCG.cginc"

float _T;
float2 _Size;

float sat(float x) { return clamp(x, 0.0, 1.0); }
float modp(float x, float y) { return x - y * floor(x / y); }
float2 rot(float2 p, float a) { float s = sin(a); float c = cos(a); return float2(c * p.x - s * p.y, s * p.x + c * p.y); }
float3 mono(float v) { return lerp(float3(0.03, 0.03, 0.05), float3(0.97, 0.96, 0.93), v); }
float3 hue(float h) { return 0.5 + 0.5 * cos(6.28318 * (h + float3(0.0, 0.33, 0.67))); }
float3 tone(float3 c) { return 1.0 - exp(-c * 1.5); }
// Antialiased step at zero, w is the transition half-width.
float aas(float d, float w) { return smoothstep(-w, w, d); }
// Folds the plane into n mirrored wedges around the x axis.
float2 kaleido(float2 p, float n, float spin) { float a = atan2(p.y, p.x) + spin; float s = 6.28318 / n; a = abs(modp(a + s * 0.5, s) - s * 0.5); return length(p) * float2(cos(a), sin(a)); }
float hash(float2 p) { float3 q = frac(float3(p.x, p.y, p.x) * 0.1031); q += dot(q, q.yzx + 33.33); return frac((q.x + q.y) * q.z); }
float vnoise(float2 p) { float2 i = floor(p); float2 f = frac(p); f = f * f * (3.0 - 2.0 * f); return lerp(lerp(hash(i), hash(i + float2(1.0, 0.0)), f.x), lerp(hash(i + float2(0.0, 1.0)), hash(i + float2(1.0, 1.0)), f.x), f.y); }
float fbm(float2 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { v += a * vnoise(p); p = rot(p, 0.6) * 2.03 + 3.1; a *= 0.5; } return v / 0.94; }
// x: distance to the nearest point, y: distance to the cell edge, z: cell id.
float3 voronoi(float2 p, float t) {
    float2 i = floor(p); float2 f = frac(p); float d1 = 8.0; float d2 = 8.0; float id = 0.0;
    for (int y = -1; y <= 1; y++) { for (int x = -1; x <= 1; x++) {
        float2 g = float2(float(x), float(y)); float h = hash(i + g); float h2 = hash(i + g + 19.7);
        float2 r = g + 0.5 + 0.4 * float2(sin(6.28318 * h + t), cos(6.28318 * h2 + t)) - f; float d = length(r);
        if (d < d1) { d2 = d1; d1 = d; id = h; } else if (d < d2) { d2 = d; } } }
    return float3(d1, d2 - d1, id);
}
// Offset from the centre of the pointy-top hexagon (circumradius 1) holding p.
float2 hexcell(float2 p) {
    float2 s = float2(1.7320508, 3.0); float2 a = p - s * floor(p / s + 0.5); float2 q = p - s * 0.5; float2 b = q - s * floor(q / s + 0.5);
    return dot(a, a) < dot(b, b) ? a : b;
}
float hexdist(float2 h) { h = abs(h); return max(h.x, h.x * 0.5 + h.y * 0.8660254); }
float seg(float2 p, float2 a, float2 b) { float2 e = b - a; float2 w = p - a; return length(w - e * sat(dot(w, e) / dot(e, e))); }
float glow(float d) { return 0.008 / (d + 0.007); }
float3 stars(float2 p, float t) { float2 i = floor(p); float h = hash(i); float2 f = frac(p) - 0.5 - 0.35 * float2(sin(h * 90.0), cos(h * 70.0)); return float3(0.85, 0.9, 1.0) * step(0.55, h) * smoothstep(0.075 * h, 0.0, length(f)) * (0.7 + 0.3 * sin(t * 0.8 + h * 50.0)); }

struct KIVaryings { float4 pos : SV_POSITION; float2 uv : TEXCOORD0; };

KIVaryings KIVert(appdata_img v)
{
    KIVaryings o;
    o.pos = UnityObjectToClipPos(v.vertex);
    o.uv = v.texcoord;
    return o;
}

#define KI_FRAG \
    float4 KIFrag(KIVaryings i) : SV_Target \
    { \
        float2 p = (i.uv * 2.0 - 1.0) * _Size / min(_Size.x, _Size.y); \
        float3 c = saturate(illusion(p, _T)); \
        return float4(KIOutput(c), 1.0); \
    }

// Colours are authored in sRGB; convert when the project renders in linear space.
float3 KIOutput(float3 c)
{
#ifdef UNITY_COLORSPACE_GAMMA
    return c;
#else
    return GammaToLinearSpace(c);
#endif
}
#endif
