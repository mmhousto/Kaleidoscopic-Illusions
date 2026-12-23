Shader "Illusions/haunted/HauntedHall"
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
                float2 q = rot(p, 0.12 * sin(t * 0.25));
                float m = max(abs(q.x), abs(q.y) * 0.62);
                float z = 0.55 / max(m, 0.02) + t * 0.35;
                bool wall = abs(q.x) > abs(q.y) * 0.62;
                float u = wall ? q.y / max(abs(q.x), 0.001) : q.x / max(abs(q.y), 0.001);
                float v;
                float3 c;
                if (wall) {
                    float st = abs(frac(z * 3.0) - 0.5);
                    v = smoothstep(0.2, 0.24, st);
                    c = lerp(float3(0.28, 0.06, 0.24), float3(0.48, 0.12, 0.34), v);
                    float2 o = float2((frac(z) - 0.5) * 1.6, u - 0.15);
                    float door = max(abs(o.x) - 0.34, abs(o.y + 0.35) - 0.75);
                    c = lerp(c, float3(0.93, 0.72, 0.28), smoothstep(0.03, -0.02, door - 0.05));
                    c = lerp(c, float3(0.05, 0.02, 0.09), smoothstep(0.03, -0.02, door));
                }
                else {
                    v = modp(floor(z * 2.0) + floor(u * 2.0), 2.0);
                    c = q.y < 0.0 ? lerp(float3(0.08, 0.05, 0.13), float3(0.8, 0.76, 0.86), v) : float3(0.17, 0.07, 0.22) + 0.07 * v;
                }
                return c * sat(m * 1.9 + 0.02) + float3(0.35, 0.95, 0.5) * 0.05 / (m + 0.07);
            }

            KI_FRAG
            ENDCG
        }
    }
}
