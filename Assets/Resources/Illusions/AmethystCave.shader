Shader "Illusions/jewels/AmethystCave"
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
                float r = length(p);
                float a = atan2(p.y, p.x);
                float3 c = float3(0.04, 0.0, 0.1);
                for (int i = 0; i < 8; i++) {
                    float k = float(i);
                    float n = 26.0 - 2.0 * k;
                    float z = frac(k / 8.0 + t * 0.025);
                    float s = 0.12 + 1.9 * z * z;
                    float w = a / 6.28318 * n + k * 0.37;
                    float id = floor(w);
                    float f = frac(w) - 0.5;
                    float h = hash(float2(modp(id, n), k));
                    float tip = s * (0.62 + 0.55 * h);
                    float wd = 0.5 * sat((r - tip) / (0.25 * s));
                    float m = smoothstep(0.03, -0.03, abs(f) - wd);
                    float3 b = lerp(float3(0.3, 0.08, 0.6), float3(0.85, 0.6, 1.0), f > 0.0 ? 0.25 + 0.3 * h : 0.75) * (0.35 + 0.75 * sat(1.0 - (r - tip) * 1.1));
                    b += 0.35 * smoothstep(0.05, 0.0, abs(f));
                    float al = smoothstep(0.0, 0.15, z) * smoothstep(1.0, 0.8, z);
                    c = lerp(c, b, m * al);
                }
                return c + float3(0.9, 0.6, 1.0) * 0.03 / (r + 0.1);
            }

            KI_FRAG
            ENDCG
        }
    }
}
