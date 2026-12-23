Shader "Illusions/haunted/GhostParade"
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
                float3 c = lerp(float3(0.02, 0.03, 0.1), float3(0.2, 0.08, 0.3), sat(0.5 - p.y * 0.4)) + stars(p * 7.0, t);
                for (int i = 0; i < 9; i++) {
                    float k = float(i);
                    float z = 0.35 + 0.075 * k;
                    float2 o = float2(modp(k * 1.37 + t * 0.1 * z * 2.0, 3.4) - 1.7, 1.25 * sin(k * 2.4) + 0.08 * sin(t * 0.9 + k * 1.7));
                    float2 q = (p - o) / (0.44 * z);
                    float w = 0.62 + 0.05 * sin(q.y * 5.0 + t * 1.3 + k);
                    float hem = -0.95 + 0.13 * sin(q.x * 11.0 + t * 1.5);
                    float d = q.y > 0.0 ? length(q) - 0.62 : max(abs(q.x) - w, hem - q.y);
                    float m = smoothstep(0.03, -0.03, d);
                    float eye = smoothstep(0.03, -0.03, length((float2(abs(q.x + 0.06) - 0.2, q.y - 0.12)) * float2(1.2, 0.8)) - 0.1);
                    float mo = smoothstep(0.03, -0.03, length(float2(q.x + 0.06, q.y + 0.17)) - 0.08);
                    float3 g = lerp(float3(0.55, 0.6, 0.9), float3(0.97, 0.98, 1.0), k / 8.0) * (1.0 - 0.35 * sat(-q.y));
                    g = lerp(g, float3(0.08, 0.04, 0.16), max(eye, mo));
                    c = lerp(c, g, m * 0.93);
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
