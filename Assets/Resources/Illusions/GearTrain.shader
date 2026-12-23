Shader "Illusions/clockwork/GearTrain"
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
                float2 q = p * 1.35;
                float3 c = float3(0.1, 0.07, 0.06) + 0.03 * vnoise(p * 60.0);
                for (int y = -2; y <= 2; y++) {
                    for (int x = -1; x <= 1; x++) {
                        float s = modp(float(x) + float(y) + 8.0, 2.0) * 2.0 - 1.0;
                        float2 o = float2(float(x), float(y));
                        float2 d = q - o;
                        float r = length(d);
                        float a = atan2(d.y, d.x) * s + t * 0.3 + (s > 0.0 ? 0.0 : 0.1963);
                        float tooth = 0.5 + 0.055 * clamp(sin(a * 16.0) * 2.5, -1.0, 1.0);
                        float m = smoothstep(0.008, -0.008, r - tooth);
                        float sp = abs(modp(a, 1.0472) - 0.5236) * r;
                        float hole = smoothstep(0.0, 0.015, r - 0.2) * smoothstep(0.0, 0.015, 0.38 - r) * smoothstep(0.055, 0.07, sp);
                        m *= 1.0 - hole;
                        m *= smoothstep(0.05, 0.065, r);
                        float3 b = s > 0.0 ? float3(0.85, 0.6, 0.25) : float3(0.72, 0.42, 0.28);
                        b *= 0.7 + 0.35 * dot(d / max(r, 0.01), float2(-0.6, 0.8)) + 0.18 * sin(r * 90.0) * step(0.39, r);
                        b += 0.25 * smoothstep(0.012, 0.0, abs(r - 0.42));
                        c = lerp(c * (1.0 - 0.5 * smoothstep(0.07, 0.0, r - tooth)), b, m);
                    }
                }
                return c;
            }

            KI_FRAG
            ENDCG
        }
    }
}
