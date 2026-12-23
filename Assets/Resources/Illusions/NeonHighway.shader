Shader "Illusions/synthwave/NeonHighway"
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
                float hz = 0.08;
                float3 c = lerp(float3(0.55, 0.05, 0.45), float3(0.04, 0.01, 0.16), sat((p.y - hz) * 1.3));
                float2 s = p - float2(0.0, 0.42);
                float sd = length(s);
                float cut = step(0.0, s.y + 0.06) + step(0.32, frac(s.y * 13.0 + 0.2));
                c = lerp(c, lerp(float3(1.0, 0.15, 0.55), float3(1.0, 0.85, 0.25), sat(s.y * 1.6 + 0.5)), smoothstep(0.385, 0.375, sd) * sat(cut));
                c += float3(0.9, 0.2, 0.5) * 0.05 / (abs(sd - 0.38) + 0.12);
                if (p.y < hz) {
                    float z = 0.32 / (hz - p.y + 0.004);
                    float2 g = float2(p.x * z * 1.6, z + t * 0.7);
                    float2 f = abs(frac(g) - 0.5);
                    float lw = 0.012 * z + 0.012;
                    float l = max(smoothstep(0.5 - lw * 2.0, 0.5, f.x), smoothstep(0.5 - lw * 2.0, 0.5, f.y));
                    c = float3(0.04, 0.0, 0.12) + float3(0.1, 0.9, 1.0) * l * exp(-z * 0.13) + float3(0.9, 0.1, 0.6) * exp(-(hz - p.y) * 14.0) * 0.7;
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
