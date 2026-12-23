Shader "Illusions/candy/SprinkleSpin"
{
    Properties
    {
        [HideInInspector] _MainTex ("Unused", 2D) = "white" {}
        _T ("Time", Float) = 0
        _Size ("Output size", Vector) = (9, 16, 0, 0)
    }
    SubShader
    {
        Cull Off ZWrite Off ZTest Always
        Pass
        {
            CGPROGRAM
            #pragma target 3.5
            #pragma vertex KIVert
            #pragma fragment KIFrag
            #include "../../Shaders/KICommon.cginc"

            float3 illusion(float2 p, float t)
            {
                float3 c = float3(0.0, 0.0, 0.0);
                float r = length(p);
                float a = atan2(p.y, p.x);
                c = lerp(float3(0.6, 0.9, 0.86), float3(0.75, 0.97, 0.93), step(0.5, frac((a + t * 0.05) / 6.28318 * 12.0)));
                float edge = 0.94 + 0.035 * sin(a * 9.0 + 0.4 * sin(t * 0.5));
                c = lerp(c, c * 0.75, smoothstep(1.09, 0.96, length(p + float2(-0.03, 0.05))));
                c = lerp(c, float3(0.86, 0.58, 0.3), smoothstep(0.995, 0.98, r));
                float3 ic = float3(1.0, 0.5, 0.72) * (1.08 - 0.5 * abs(r - 0.62));
                c = lerp(c, ic, smoothstep(0.012, -0.012, r - edge) * smoothstep(-0.012, 0.012, r - 0.33 - 0.02 * sin(a * 7.0)));
                for (int j = 0; j < 7; j++) {
                    float k = float(j);
                    float R = 0.42 + 0.075 * k;
                    float n = floor(9.0 + 3.0 * k);
                    float b = a + t * 0.09 * (modp(k, 2.0) * 2.0 - 1.0) + k;
                    float s = 6.28318 / n;
                    float id = floor(b / s);
                    float2 d = float2((frac(b / s) - 0.5) * s * R, r - R);
                    d = rot(d, 6.28318 * hash(float2(id, k)));
                    float e = length(float2(max(abs(d.x) - 0.028, 0.0), d.y)) - 0.012;
                    c = lerp(c, hue(hash(float2(id + 5.0, k)) * 2.0) * 0.8 + 0.2, smoothstep(0.005, -0.005, e) * step(R, 0.88));
                }
                c = lerp(c, lerp(float3(0.42, 0.8, 0.78), float3(0.55, 0.88, 0.85), step(0.5, frac(r * 9.0 - t * 0.3))), smoothstep(0.27, 0.255, r));
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
