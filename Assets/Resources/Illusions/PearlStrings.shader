Shader "Illusions/jewels/PearlStrings"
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
                float3 c = lerp(float3(0.1, 0.06, 0.2), float3(0.25, 0.1, 0.25), sat(p.y * 0.4 + 0.5));
                for (int i = 0; i < 9; i++) {
                    float k = float(i);
                    float R = 0.13 + 0.17 * k;
                    float n = floor(6.28318 * R / 0.165);
                    float dir = modp(k, 2.0) * 2.0 - 1.0;
                    float r = length(p);
                    float w = (atan2(p.y, p.x) + dir * t * 0.12 / (0.5 + R)) / 6.28318 * n;
                    float f = (frac(w) - 0.5) * 6.28318 * R / n;
                    float2 d = float2(f, r - R) / 0.08;
                    float a = atan2(p.y, p.x);
                    float2 e = float2(-d.x * sin(a) + d.y * cos(a), d.x * cos(a) + d.y * sin(a));
                    float l = length(d);
                    float3 b = lerp(float3(1.0, 0.96, 0.92), hue(floor(w) * 0.09 + k * 0.2 + 0.1 * e.y), 0.22) * (1.02 - 0.55 * l * l + 0.22 * e.y);
                    b += 0.7 * smoothstep(0.3, 0.1, length(e - float2(-0.32, 0.38))) + 0.18 * smoothstep(0.25, 0.0, abs(l - 0.75)) * sat(-e.y);
                    c = lerp(c, b, smoothstep(1.03, 0.95, l));
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
