Shader "Illusions/haunted/PumpkinSpiral"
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
                float lr = log(r + 0.001) * 2.0;
                float2 q = float2(a / 6.28318 * 8.0 + lr * 0.5, lr * 1.25 - t * 0.25);
                q.x += t * 0.06;
                float2 f = frac(q) - 0.5;
                f = float2(f.x, f.y) * 2.4;
                float3 c = float3(0.09, 0.03, 0.14);
                float d = length(f * float2(0.85, 1.0)) - 0.88;
                float rib = abs(cos(f.x * 4.2));
                float3 b = float3(1.0, 0.46, 0.06) * (0.62 + 0.38 * rib) * (1.08 - 0.35 * dot(f, f));
                float2 e = float2(abs(f.x) - 0.34, f.y - 0.2);
                float eye = max(-e.y - 0.12, e.y + abs(e.x) * 1.7 - 0.16);
                float mouth = max(abs(f.x) - 0.55, abs(f.y + 0.34 - 0.45 * f.x * f.x) - 0.1 + 0.05 * step(0.0, sin(f.x * 17.0)));
                b = lerp(b, float3(1.0, 0.93, 0.45), smoothstep(0.03, -0.03, min(eye, mouth)));
                c = lerp(c, float3(0.25, 0.5, 0.15), smoothstep(0.03, -0.03, max(abs(f.x) - 0.1, abs(f.y - 0.93) - 0.14)));
                c = lerp(c, b, smoothstep(0.04, -0.04, d));
                return lerp(float3(0.05, 0.02, 0.08), c, smoothstep(0.05, 0.2, r));
            }

            KI_FRAG
            ENDCG
        }
    }
}
